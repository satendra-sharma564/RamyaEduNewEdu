
import { Router } from 'express';

import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';

import { auth, db } from '../config/firebase.js';
import { FieldValue } from 'firebase-admin/firestore';
import { z } from 'zod';
import { enforceSchoolSubscriptionForRequest } from '../utils/subscription-enforcement.js';

const router = Router();

// School + School Admin validation
const schoolSchema = z.object({
    name: z.string().trim().min(2, 'School name is required'),

    schoolCode: z
        .string()
        .trim()
        .toUpperCase()
        .regex(/^[A-Z0-9-]{3,20}$/, 'Invalid school code'),

    email: z.string().trim().email('Valid school email is required'),

    phone: z.string().trim().min(10).max(15),

    address: z.string().trim().min(5),

    principalName: z.string().trim().optional(),

    website: z.string().trim().url().optional().or(z.literal('')),

    adminName: z.string().trim().min(2, 'Admin name is required'),

    adminEmail: z.string().trim().email('Valid admin email is required'),

    adminPhone: z.string().trim().min(10).max(15),

    adminPassword: z
        .string()
        .min(8, 'Temporary password must be at least 8 characters'),
});

// GET: Logged-in School Admin's own school details
router.get(
    '/my-school',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const authenticatedReq = req as AuthenticatedRequest;
            const uid = authenticatedReq.user!.uid;

            // Get schoolId from authenticated user's Firestore profile
            const userSnapshot = await db
                .collection('users')
                .doc(uid)
                .get();

            if (!userSnapshot.exists) {
                res.status(404).json({
                    success: false,
                    message: 'School Admin profile not found',
                });
                return;
            }

            const userData = userSnapshot.data();
            const schoolId = userData?.schoolId;

            if (
                userData?.role !== 'school_admin' ||
                typeof schoolId !== 'string' ||
                !schoolId
            ) {
                res.status(403).json({
                    success: false,
                    message: 'School access could not be verified',
                });
                return;
            }

            const schoolSnapshot = await db
                .collection('schools')
                .doc(schoolId)
                .get();

            if (!schoolSnapshot.exists) {
                res.status(404).json({
                    success: false,
                    message: 'School details not found',
                });
                return;
            }

            const school = schoolSnapshot.data();

            // Verify school ownership
            if (school?.adminUid !== uid) {
                res.status(403).json({
                    success: false,
                    message: 'School ownership verification failed',
                });
                return;
            }

            if (
                !(await enforceSchoolSubscriptionForRequest(
                    schoolId,
                    authenticatedReq,
                    res
                ))
            ) {
                return;
            }

            res.setHeader('Cache-Control', 'no-store');

            res.status(200).json({
                success: true,
                school: {
                    id: schoolSnapshot.id,
                    ...school,
                },
            });
        } catch (error) {
            console.error('Fetch my school error:', error);

            res.status(500).json({
                success: false,
                message: 'Unable to load school details',
            });
        }
    }
);

// GET: All registered schools (Super Admin only)
router.get(
    '/',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (_req, res) => {
        try {
            const snapshot = await db
                .collection('schools')
                .orderBy('createdAt', 'desc')
                .get();

            const schools = snapshot.docs.map((doc) => ({
                id: doc.id,
                ...doc.data(),
            }));

            res.status(200).json({
                success: true,
                total: schools.length,
                schools,
            });
        } catch (error) {
            console.error('Fetch schools error:', error);

            res.status(500).json({
                success: false,
                message: 'Unable to fetch schools',
            });
        }
    }
);

// POST: Create School + School Admin
router.post(
    '/',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        let createdUid: string | null = null;

        try {
            const validation = schoolSchema.safeParse(req.body);

            if (!validation.success) {
                res.status(400).json({
                    success: false,
                    message: 'Invalid school or admin information',
                    errors: validation.error.flatten(),
                });
                return;
            }

            const school = validation.data;

            // Create Firebase Authentication account
            const adminUser = await auth.createUser({
                email: school.adminEmail,
                password: school.adminPassword,
                displayName: school.adminName,
                emailVerified: false,
                disabled: false,
            });

            createdUid = adminUser.uid;

            // Assign School Admin role
            await auth.setCustomUserClaims(adminUser.uid, {
                role: 'school_admin',
            });

            const schoolRef = db
                .collection('schools')
                .doc(school.schoolCode);

            const userRef = db
                .collection('users')
                .doc(adminUser.uid);

            // Create school and admin profile together
            await db.runTransaction(async (transaction) => {
                transaction.create(schoolRef, {
                    name: school.name,
                    schoolCode: school.schoolCode,
                    email: school.email,
                    phone: school.phone,
                    address: school.address,
                    principalName: school.principalName || '',
                    website: school.website || '',

                    branding: {
                        logo: null,
                        banner: null,
                    },

                    adminUid: adminUser.uid,
                    adminName: school.adminName,
                    adminEmail: school.adminEmail,
                    adminPhone: school.adminPhone,

                    status: 'active',
                    createdAt: FieldValue.serverTimestamp(),
                    updatedAt: FieldValue.serverTimestamp(),
                });

                transaction.create(userRef, {
                    uid: adminUser.uid,
                    name: school.adminName,
                    email: school.adminEmail,
                    phone: school.adminPhone,
                    role: 'school_admin',
                    schoolId: school.schoolCode,
                    status: 'active',
                    createdAt: FieldValue.serverTimestamp(),
                    updatedAt: FieldValue.serverTimestamp(),
                });
            });

            createdUid = null;

            res.status(201).json({
                success: true,
                message: 'School and School Admin created successfully',
                schoolId: school.schoolCode,
                adminUid: adminUser.uid,
                adminEmail: school.adminEmail,
            });
        } catch (error: unknown) {
            // Remove newly created Auth account if Firestore creation fails
            if (createdUid) {
                try {
                    await auth.deleteUser(createdUid);
                } catch (cleanupError) {
                    console.error('Admin account cleanup failed:', cleanupError);
                }
            }

            const firebaseError = error as {
                code?: number | string;
            };

            if (
                firebaseError.code === 6 ||
                firebaseError.code === 'already-exists'
            ) {
                res.status(409).json({
                    success: false,
                    message: 'This school code is already registered',
                });
                return;
            }

            if (firebaseError.code === 'auth/email-already-exists') {
                res.status(409).json({
                    success: false,
                    message: 'A user with this admin email already exists',
                });
                return;
            }

            console.error('Create school and admin error:', error);

            res.status(500).json({
                success: false,
                message: 'Unable to create school and School Admin',
            });
        }
    }
);

export const schoolStatusSchema = z.object({
    status: z.enum(['active', 'inactive']),
});

// PATCH: Update school status (Super Admin only)
router.patch(
    '/:id/status',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const rawId = req.params.id;
            const id = Array.isArray(rawId) ? rawId[0] ?? '' : rawId ?? '';
            const parsed = schoolStatusSchema.safeParse(req.body);
            if (!parsed.success) {
                res.status(400).json({
                    success: false,
                    message: 'Status must be active or inactive',
                });
                return;
            }

            const schoolRef = db.collection('schools').doc(id);
            const snap = await schoolRef.get();
            if (!snap.exists) {
                res.status(404).json({
                    success: false,
                    message: 'School not found',
                });
                return;
            }

            await schoolRef.update({
                status: parsed.data.status,
                updatedAt: FieldValue.serverTimestamp(),
            });

            const adminUid = snap.data()?.adminUid;
            if (typeof adminUid === 'string' && adminUid) {
                await db.collection('users').doc(adminUid).update({
                    status: parsed.data.status,
                    updatedAt: FieldValue.serverTimestamp(),
                });
            }

            const updated = await schoolRef.get();
            res.status(200).json({
                success: true,
                school: { id: updated.id, ...updated.data() },
            });
        } catch (error) {
            console.error('Update school status error:', error);
            res.status(500).json({
                success: false,
                message: 'Unable to update school status',
            });
        }
    }
);

export default router;
