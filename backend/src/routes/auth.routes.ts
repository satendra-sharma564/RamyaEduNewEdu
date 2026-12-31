
import { Router } from 'express';
import { FieldValue } from 'firebase-admin/firestore';
import { z } from 'zod';

import {
    verifyFirebaseToken,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';

import { auth, db } from '../config/firebase.js';
import {
    enforceSchoolSubscriptionForRequest,
    evaluateAndSyncSchoolAccess,
    resolveUserSchoolId,
    type SubscriptionAccessState,
} from '../utils/subscription-enforcement.js';

const router = Router();

const profileSchema = z.object({
    name: z.string().trim().min(2).max(100),
    phone: z.string().trim().regex(/^[0-9+\-\s()]{10,20}$/),
});

// GET: Logged-in user's authentication details
router.get('/me', verifyFirebaseToken, async (req, res) => {
    const authenticatedReq = req as AuthenticatedRequest;

    // Prevent browser caching of authentication responses.
    res.setHeader(
        'Cache-Control',
        'no-store, no-cache, must-revalidate, proxy-revalidate'
    );
    res.setHeader('Pragma', 'no-cache');
    res.setHeader('Expires', '0');

    let subscriptionAccess: SubscriptionAccessState | null = null;
    const role = authenticatedReq.user?.role ?? '';
    const uid = authenticatedReq.user?.uid ?? '';
    if (uid && role && role !== 'super_admin') {
        const schoolId = await resolveUserSchoolId(uid);
        if (schoolId) {
            subscriptionAccess = await evaluateAndSyncSchoolAccess(schoolId);
            if (subscriptionAccess.accessMode === 'blocked') {
                res.status(403).json({
                    success: false,
                    code: subscriptionAccess.reasonCode,
                    accessMode: 'blocked',
                    message: subscriptionAccess.message,
                    subscriptionAccess,
                });
                return;
            }
        }
    }

    res.status(200).json({
        success: true,
        message: 'Authentication successful',
        user: authenticatedReq.user,
        ...(subscriptionAccess ? { subscriptionAccess } : {}),
    });
});
// GET: Logged-in user's profile
router.get('/profile', verifyFirebaseToken, async (req, res) => {
    try {
        const authenticatedReq = req as AuthenticatedRequest;
        const uid = authenticatedReq.user!.uid;
        const role = authenticatedReq.user!.role;

        if (
            ![
                'super_admin',
                'school_admin',
                'teacher',
                'student',
                'parent',
                'non_teaching_staff',
            ].includes(role || '')
        ) {
            res.status(403).json({
                success: false,
                message: 'Profile access denied',
            });
            return;
        }

        const [authUser, profileSnapshot] = await Promise.all([
            auth.getUser(uid).catch(() => null),
            db.collection('users').doc(uid).get(),
        ]);

        const profile = profileSnapshot.exists
            ? profileSnapshot.data()
            : {};

        res.status(200).json({
            success: true,
            profile: {
                uid,
                name: profile?.name || authUser?.displayName || '',
                email: authUser?.email || profile?.email || authenticatedReq.user?.email || '',
                phone: profile?.phone || '',
                role,
                schoolId: profile?.schoolId || null,
                photoURL: authUser?.photoURL || '',
            },
        });
    } catch (error) {
        console.error('Fetch profile error:', error);

        res.status(500).json({
            success: false,
            message: 'Unable to load profile',
        });
    }
});

// PUT: Update logged-in user's profile
router.put('/profile', verifyFirebaseToken, async (req, res) => {
    try {
        const authenticatedReq = req as AuthenticatedRequest;
        const uid = authenticatedReq.user!.uid;
        const role = authenticatedReq.user!.role;

        if (
            ![
                'super_admin',
                'school_admin',
                'teacher',
                'student',
                'parent',
                'non_teaching_staff',
            ].includes(role || '')
        ) {
            res.status(403).json({
                success: false,
                message: 'Profile update denied',
            });
            return;
        }

        const validation = profileSchema.safeParse(req.body);

        if (!validation.success) {
            res.status(400).json({
                success: false,
                message: 'Please enter a valid name and phone number',
                errors: validation.error.flatten(),
            });
            return;
        }

        const { name, phone } = validation.data;

        const userRef = db.collection('users').doc(uid);
        const userSnapshot = await userRef.get();
        const existingProfile = userSnapshot.data();

        // Enforce active subscription before allowing profile updates for school roles
        if (role && role !== 'super_admin' && existingProfile?.schoolId) {
            const allowed = await enforceSchoolSubscriptionForRequest(
                String(existingProfile.schoolId),
                authenticatedReq,
                res
            );
            if (!allowed) {
                return;
            }
        }

        // Never allow the client to change UID, role or schoolId.
        if (
            role === 'school_admin' &&
            (!existingProfile?.schoolId || existingProfile.role !== 'school_admin')
        ) {
            res.status(403).json({
                success: false,
                message: 'School Admin profile could not be verified',
            });
            return;
        }

        // Update Firebase Authentication display name.
        await auth.updateUser(uid, {
            displayName: name,
        });

        // Update the user's own Firestore profile.
        await userRef.set(
            {
                uid,
                name,
                phone,
                role,
                updatedAt: FieldValue.serverTimestamp(),
                ...(existingProfile?.schoolId
                    ? { schoolId: existingProfile.schoolId }
                    : {}),
            },
            { merge: true }
        );

        // Keep School Admin / Staff profile details synchronized.
        if (role === 'school_admin' && existingProfile?.schoolId) {
            await db
                .collection('schools')
                .doc(existingProfile.schoolId)
                .update({
                    adminName: name,
                    adminPhone: phone,
                    updatedAt: FieldValue.serverTimestamp(),
                });
        } else if (
            (role === 'teacher' || role === 'non_teaching_staff') &&
            existingProfile?.schoolId &&
            existingProfile?.staffId
        ) {
            await db
                .collection('schools')
                .doc(existingProfile.schoolId)
                .collection('staff')
                .doc(existingProfile.staffId)
                .update({
                    name,
                    phone,
                    updatedAt: FieldValue.serverTimestamp(),
                });
        } else if (
            role === 'student' &&
            existingProfile?.schoolId &&
            existingProfile?.studentId
        ) {
            await db
                .collection('schools')
                .doc(existingProfile.schoolId)
                .collection('students')
                .doc(existingProfile.studentId)
                .update({
                    name,
                    phone,
                    updatedAt: FieldValue.serverTimestamp(),
                });
        }

        res.status(200).json({
            success: true,
            message: 'Profile updated successfully',
            profile: {
                uid,
                name,
                phone,
                email: authenticatedReq.user!.email || '',
                role,
            },
        });
    } catch (error) {
        console.error('Update profile error:', error);

        res.status(500).json({
            success: false,
            message: 'Unable to update profile',
        });
    }
});

export default router;
