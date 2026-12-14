import { Router, type Response } from 'express';
import { FieldValue, Timestamp } from 'firebase-admin/firestore';
import { z } from 'zod';

import { auth, db } from '../config/firebase.js';
import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';
import { resolveSchoolAdminContext } from '../utils/school-access.js';

const router = Router();

export const staffSchema = z.object({
    employeeId: z.string().trim().min(1, 'Employee ID is required').max(40),
    name: z.string().trim().min(2, 'Name is required').max(120),
    roleCategory: z
        .enum(['Teacher', 'Non-Teaching Staff'])
        .default('Teacher'),
    subjectOrDepartment: z.string().trim().min(1, 'Department/Subject required').max(100),
    qualification: z.string().trim().max(100).optional().default(''),
    phone: z.string().trim().min(7, 'Phone is required').max(20),
    email: z
        .string()
        .trim()
        .email('Invalid email')
        .optional()
        .or(z.literal(''))
        .default(''),
    status: z.enum(['Active', 'Inactive']).default('Active'),
    createLogin: z.boolean().optional().default(false),
    password: z.string().optional().default(''),
});

export const provisionStaffLoginSchema = z.object({
    email: z.string().trim().email('Valid email is required'),
    password: z
        .string()
        .min(8, 'Temporary password must be at least 8 characters'),
});

export const schoolClassSchema = z.object({
    className: z.string().trim().min(1, 'Class name is required').max(60),
    section: z.string().trim().min(1, 'Section is required').max(20),
    classTeacherName: z.string().trim().max(120).optional().default(''),
    subjects: z.array(z.string().trim().min(1)).default([]),
    roomNo: z.string().trim().max(30).optional().default(''),
    capacity: z.coerce.number().int().min(1).max(500).default(40),
});

export const timetableSlotSchema = z.object({
    className: z.string().trim().min(1).max(60),
    section: z.string().trim().min(1).max(20),
    dayOfWeek: z.enum([
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
    ]),
    periodNumber: z.coerce.number().int().min(1).max(12),
    startTime: z.string().trim().min(1).max(20),
    endTime: z.string().trim().min(1).max(20),
    subject: z.string().trim().min(1).max(80),
    teacherName: z.string().trim().min(1).max(120),
    roomNo: z.string().trim().max(30).optional().default(''),
});

function sendError(res: Response, message: string, status = 400): void {
    res.status(status).json({ success: false, message });
}

function paramId(raw: string | string[] | undefined): string {
    return Array.isArray(raw) ? raw[0] ?? '' : raw ?? '';
}

// --- TEACHERS & STAFF ---
router.get(
    '/staff',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const snap = await db
                .collection('schools')
                .doc(schoolId)
                .collection('staff')
                .orderBy('createdAt', 'desc')
                .get();

            const items = snap.docs.map((doc) => ({
                id: doc.id,
                ...doc.data(),
                createdAt:
                    doc.data().createdAt?.toDate?.()?.toISOString?.() ?? null,
            }));

            res.status(200).json({ success: true, staff: items });
        } catch (error) {
            console.error('List staff error:', error);
            sendError(res, 'Unable to load teachers & staff', 500);
        }
    }
);

router.post(
    '/staff',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = staffSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid staff details'
                );
                return;
            }

            const { createLogin, password, ...staffFields } = parsed.data;
            if (createLogin) {
                if (!staffFields.email) {
                    sendError(res, 'Email is required to create portal login');
                    return;
                }
                if (password.length < 8) {
                    sendError(
                        res,
                        'Temporary password must be at least 8 characters'
                    );
                    return;
                }
            }

            const empLower = staffFields.employeeId.trim().toLowerCase();
            const ref = db
                .collection('schools')
                .doc(schoolId)
                .collection('staff');
            const dup = await ref
                .where('employeeIdLower', '==', empLower)
                .limit(1)
                .get();
            if (!dup.empty) {
                sendError(res, 'Employee ID already exists in this school', 409);
                return;
            }

            let createdAuthUid = '';
            const assignedRole =
                staffFields.roleCategory === 'Teacher'
                    ? 'teacher'
                    : 'non_teaching_staff';

            if (createLogin) {
                try {
                    const userRec = await auth.createUser({
                        email: staffFields.email,
                        password,
                        displayName: staffFields.name,
                        disabled: staffFields.status !== 'Active',
                    });
                    createdAuthUid = userRec.uid;
                    await auth.setCustomUserClaims(createdAuthUid, {
                        role: assignedRole,
                    });
                } catch (authErr: unknown) {
                    const code = (authErr as { code?: string })?.code;
                    if (code === 'auth/email-already-exists') {
                        sendError(
                            res,
                            'A portal user with this email already exists',
                            409
                        );
                        return;
                    }
                    throw authErr;
                }
            }

            const now = Timestamp.now();
            const docRef = ref.doc();
            const payload = {
                ...staffFields,
                schoolId,
                employeeIdLower: empLower,
                hasLogin: Boolean(createdAuthUid),
                authUid: createdAuthUid,
                createdAt: now,
                updatedAt: now,
            };

            try {
                await docRef.set(payload);
                if (createdAuthUid) {
                    await db
                        .collection('users')
                        .doc(createdAuthUid)
                        .set({
                            uid: createdAuthUid,
                            name: staffFields.name,
                            email: staffFields.email,
                            phone: staffFields.phone,
                            role: assignedRole,
                            schoolId,
                            staffId: docRef.id,
                            employeeId: staffFields.employeeId,
                            subjectOrDepartment:
                                staffFields.subjectOrDepartment,
                            status:
                                staffFields.status === 'Active'
                                    ? 'active'
                                    : 'inactive',
                            createdAt: FieldValue.serverTimestamp(),
                            updatedAt: FieldValue.serverTimestamp(),
                        });
                }
            } catch (writeErr) {
                if (createdAuthUid) {
                    try {
                        await auth.deleteUser(createdAuthUid);
                    } catch (_) {
                        // Best-effort rollback
                    }
                }
                throw writeErr;
            }

            res.status(201).json({
                success: true,
                staffMember: { id: docRef.id, ...payload },
            });
        } catch (error) {
            console.error('Create staff error:', error);
            sendError(res, 'Unable to save staff member', 500);
        }
    }
);

router.post(
    '/staff/:id/provision-login',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        let createdAuthUid = '';
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const id = paramId(req.params.id);
            if (!id) {
                sendError(res, 'Staff ID is required');
                return;
            }
            const parsed = provisionStaffLoginSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message ||
                        'Valid email and 8+ character password required'
                );
                return;
            }

            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('staff')
                .doc(id);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Staff member not found', 404);
                return;
            }

            const existing = snap.data() ?? {};
            if (existing.hasLogin && existing.authUid) {
                sendError(
                    res,
                    'Portal login is already active for this staff member',
                    409
                );
                return;
            }

            const assignedRole =
                existing.roleCategory === 'Non-Teaching Staff'
                    ? 'non_teaching_staff'
                    : 'teacher';

            try {
                const userRec = await auth.createUser({
                    email: parsed.data.email,
                    password: parsed.data.password,
                    displayName: String(existing.name ?? 'Staff'),
                    disabled: String(existing.status ?? 'Active') !== 'Active',
                });
                createdAuthUid = userRec.uid;
                await auth.setCustomUserClaims(createdAuthUid, {
                    role: assignedRole,
                });
            } catch (authErr: unknown) {
                const code = (authErr as { code?: string })?.code;
                if (code === 'auth/email-already-exists') {
                    sendError(
                        res,
                        'A portal user with this email already exists',
                        409
                    );
                    return;
                }
                throw authErr;
            }

            await db
                .collection('users')
                .doc(createdAuthUid)
                .set({
                    uid: createdAuthUid,
                    name: String(existing.name ?? ''),
                    email: parsed.data.email,
                    phone: String(existing.phone ?? ''),
                    role: assignedRole,
                    schoolId,
                    staffId: id,
                    employeeId: String(existing.employeeId ?? ''),
                    subjectOrDepartment: String(
                        existing.subjectOrDepartment ?? ''
                    ),
                    status:
                        String(existing.status ?? 'Active') === 'Active'
                            ? 'active'
                            : 'inactive',
                    createdAt: FieldValue.serverTimestamp(),
                    updatedAt: FieldValue.serverTimestamp(),
                });

            await docRef.update({
                email: parsed.data.email,
                hasLogin: true,
                authUid: createdAuthUid,
                updatedAt: Timestamp.now(),
            });

            createdAuthUid = '';
            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                staffMember: { id, ...refreshed.data() },
            });
        } catch (error) {
            if (createdAuthUid) {
                try {
                    await auth.deleteUser(createdAuthUid);
                } catch (_) {
                    // Best-effort rollback
                }
            }
            console.error('Provision staff login error:', error);
            sendError(res, 'Unable to create login account', 500);
        }
    }
);

router.put(
    '/staff/:id',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const id = paramId(req.params.id);
            if (!id) {
                sendError(res, 'Invalid staff ID');
                return;
            }
            const parsed = staffSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid details'
                );
                return;
            }

            const ref = db
                .collection('schools')
                .doc(schoolId)
                .collection('staff');
            const docRef = ref.doc(id);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Staff member not found', 404);
                return;
            }

            const empLower = parsed.data.employeeId.trim().toLowerCase();
            const dup = await ref
                .where('employeeIdLower', '==', empLower)
                .limit(2)
                .get();
            if (dup.docs.some((d) => d.id !== id)) {
                sendError(res, 'Employee ID already exists in this school', 409);
                return;
            }

            await docRef.update({
                ...parsed.data,
                employeeIdLower: empLower,
                updatedAt: Timestamp.now(),
            });

            res.status(200).json({
                success: true,
                staffMember: { id, ...parsed.data },
            });
        } catch (error) {
            console.error('Update staff error:', error);
            sendError(res, 'Unable to update staff member', 500);
        }
    }
);

router.delete(
    '/staff/:id',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const id = paramId(req.params.id);
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('staff')
                .doc(id);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Staff member not found', 404);
                return;
            }

            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete staff error:', error);
            sendError(res, 'Unable to delete staff member', 500);
        }
    }
);

// --- CLASSES & SUBJECTS ---
router.get(
    '/classes',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const snap = await db
                .collection('schools')
                .doc(schoolId)
                .collection('classes')
                .orderBy('className')
                .get();

            const classes = snap.docs.map((doc) => ({
                id: doc.id,
                ...doc.data(),
            }));
            res.status(200).json({ success: true, classes });
        } catch (error) {
            console.error('List classes error:', error);
            sendError(res, 'Unable to load classes', 500);
        }
    }
);

router.post(
    '/classes',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = schoolClassSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid class details'
                );
                return;
            }

            const keyLower = `${parsed.data.className.toLowerCase()}__${parsed.data.section.toLowerCase()}`;
            const ref = db
                .collection('schools')
                .doc(schoolId)
                .collection('classes');
            const dup = await ref
                .where('classSectionKey', '==', keyLower)
                .limit(1)
                .get();
            if (!dup.empty) {
                sendError(res, 'This Class and Section already exists', 409);
                return;
            }

            const now = Timestamp.now();
            const docRef = ref.doc();
            const payload = {
                ...parsed.data,
                schoolId,
                classSectionKey: keyLower,
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                schoolClass: { id: docRef.id, ...payload },
            });
        } catch (error) {
            console.error('Create class error:', error);
            sendError(res, 'Unable to save class', 500);
        }
    }
);

router.put(
    '/classes/:id',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const id = paramId(req.params.id);
            const parsed = schoolClassSchema.safeParse(req.body);
            if (!id || !parsed.success) {
                sendError(res, 'Invalid class payload');
                return;
            }

            const ref = db
                .collection('schools')
                .doc(schoolId)
                .collection('classes');
            const docRef = ref.doc(id);
            if (!(await docRef.get()).exists) {
                sendError(res, 'Class not found', 404);
                return;
            }

            const keyLower = `${parsed.data.className.toLowerCase()}__${parsed.data.section.toLowerCase()}`;
            const dup = await ref
                .where('classSectionKey', '==', keyLower)
                .limit(2)
                .get();
            if (dup.docs.some((d) => d.id !== id)) {
                sendError(res, 'This Class and Section already exists', 409);
                return;
            }

            await docRef.update({
                ...parsed.data,
                classSectionKey: keyLower,
                updatedAt: Timestamp.now(),
            });

            res.status(200).json({
                success: true,
                schoolClass: { id, ...parsed.data },
            });
        } catch (error) {
            console.error('Update class error:', error);
            sendError(res, 'Unable to update class', 500);
        }
    }
);

router.delete(
    '/classes/:id',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const id = paramId(req.params.id);
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('classes')
                .doc(id);
            if (!(await docRef.get()).exists) {
                sendError(res, 'Class not found', 404);
                return;
            }

            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete class error:', error);
            sendError(res, 'Unable to delete class', 500);
        }
    }
);

// --- TIMETABLE ---
router.get(
    '/timetable',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const snap = await db
                .collection('schools')
                .doc(schoolId)
                .collection('timetable')
                .orderBy('periodNumber')
                .get();

            const slots = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
            res.status(200).json({ success: true, slots });
        } catch (error) {
            console.error('List timetable error:', error);
            sendError(res, 'Unable to load timetable', 500);
        }
    }
);

router.post(
    '/timetable',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = timetableSlotSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid timetable slot'
                );
                return;
            }

            const slotKey = `${parsed.data.className.toLowerCase()}_${parsed.data.section.toLowerCase()}_${parsed.data.dayOfWeek}_${parsed.data.periodNumber}`;
            const ref = db
                .collection('schools')
                .doc(schoolId)
                .collection('timetable');
            const docRef = ref.doc(slotKey);
            const payload = {
                ...parsed.data,
                schoolId,
                updatedAt: Timestamp.now(),
            };
            await docRef.set(payload, { merge: true });

            res.status(201).json({
                success: true,
                slot: { id: docRef.id, ...payload },
            });
        } catch (error) {
            console.error('Save timetable error:', error);
            sendError(res, 'Unable to save timetable slot', 500);
        }
    }
);

router.delete(
    '/timetable/:id',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const id = paramId(req.params.id);
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('timetable')
                .doc(id);
            if (!(await docRef.get()).exists) {
                sendError(res, 'Timetable slot not found', 404);
                return;
            }

            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete timetable error:', error);
            sendError(res, 'Unable to delete timetable slot', 500);
        }
    }
);

export default router;
