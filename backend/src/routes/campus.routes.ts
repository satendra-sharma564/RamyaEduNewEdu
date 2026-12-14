import { Router, type Response } from 'express';
import { Timestamp } from 'firebase-admin/firestore';
import { z } from 'zod';

import { db } from '../config/firebase.js';
import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';
import { resolveSchoolAdminContext } from '../utils/school-access.js';

const router = Router();

export const transportRouteSchema = z.object({
    routeName: z.string().trim().min(2).max(120),
    vehicleNo: z.string().trim().min(2).max(40),
    driverName: z.string().trim().min(2).max(120),
    driverPhone: z.string().trim().min(7).max(20),
    stops: z.string().trim().min(2).max(300),
    capacity: z.coerce.number().int().min(1).max(150).default(40),
    status: z.enum(['Active', 'Maintenance']).default('Active'),
});

export const libraryBookSchema = z.object({
    title: z.string().trim().min(2).max(160),
    author: z.string().trim().min(2).max(120),
    isbn: z.string().trim().max(40).optional().default(''),
    category: z.string().trim().min(1).max(60),
    totalCopies: z.coerce.number().int().min(1).max(500).default(1),
    availableCopies: z.coerce.number().int().min(0).max(500).optional(),
    issuedTo: z.string().trim().max(120).optional().default(''),
});

export const noticeSchema = z.object({
    title: z.string().trim().min(2).max(160),
    description: z.string().trim().min(4).max(1200),
    audience: z
        .enum(['All', 'Students', 'Parents', 'Teachers', 'Staff'])
        .default('All'),
    priority: z.enum(['Normal', 'Important', 'Urgent']).default('Normal'),
});

export const communicationSchema = z.object({
    recipientGroup: z
        .enum(['All Parents', 'All Teachers', 'Class Specific', 'Staff'])
        .default('All Parents'),
    channel: z.enum(['In-App', 'Announcement']).default('In-App'),
    targetClass: z.string().trim().max(60).optional().default(''),
    subject: z.string().trim().min(2).max(160),
    message: z.string().trim().min(4).max(1500),
});

function sendError(res: Response, message: string, status = 400): void {
    res.status(status).json({ success: false, message });
}

function paramId(raw: string | string[] | undefined): string {
    return Array.isArray(raw) ? raw[0] ?? '' : raw ?? '';
}

// --- TRANSPORT ---
router.get(
    '/transport',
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
                .collection('transport')
                .orderBy('createdAt', 'desc')
                .get();

            res.status(200).json({
                success: true,
                routes: snap.docs.map((d) => ({ id: d.id, ...d.data() })),
            });
        } catch (error) {
            console.error('List transport error:', error);
            sendError(res, 'Unable to load transport routes', 500);
        }
    }
);

router.post(
    '/transport',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = transportRouteSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid transport route'
                );
                return;
            }

            const now = Timestamp.now();
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('transport')
                .doc();
            const payload = {
                ...parsed.data,
                schoolId,
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                route: { id: docRef.id, ...payload },
            });
        } catch (error) {
            console.error('Create transport error:', error);
            sendError(res, 'Unable to save transport route', 500);
        }
    }
);

router.delete(
    '/transport/:id',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('transport')
                .doc(paramId(req.params.id));
            if (!(await docRef.get()).exists) {
                sendError(res, 'Route not found', 404);
                return;
            }
            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete transport error:', error);
            sendError(res, 'Unable to delete transport route', 500);
        }
    }
);

// --- LIBRARY ---
router.get(
    '/library',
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
                .collection('library')
                .orderBy('createdAt', 'desc')
                .get();

            res.status(200).json({
                success: true,
                books: snap.docs.map((d) => ({ id: d.id, ...d.data() })),
            });
        } catch (error) {
            console.error('List library error:', error);
            sendError(res, 'Unable to load library catalog', 500);
        }
    }
);

router.post(
    '/library',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = libraryBookSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid book details'
                );
                return;
            }

            const now = Timestamp.now();
            const avail = Math.min(
                parsed.data.totalCopies,
                parsed.data.availableCopies ?? parsed.data.totalCopies
            );
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('library')
                .doc();
            const payload = {
                ...parsed.data,
                availableCopies: avail,
                schoolId,
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                book: { id: docRef.id, ...payload },
            });
        } catch (error) {
            console.error('Create book error:', error);
            sendError(res, 'Unable to save book', 500);
        }
    }
);

router.patch(
    '/library/:id/circulation',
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
            const action = req.body?.action;
            const borrower = String(req.body?.borrower ?? '').trim();
            if (action !== 'issue' && action !== 'return') {
                sendError(res, 'Action must be issue or return');
                return;
            }

            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('library')
                .doc(id);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Book not found', 404);
                return;
            }

            const d = snap.data() ?? {};
            const total = Number(d.totalCopies ?? 1);
            const avail = Number(d.availableCopies ?? 0);

            if (action === 'issue') {
                if (avail <= 0) {
                    sendError(res, 'No copies available to issue');
                    return;
                }
                if (!borrower) {
                    sendError(res, 'Borrower name is required');
                    return;
                }
                await docRef.update({
                    availableCopies: avail - 1,
                    issuedTo: borrower,
                    updatedAt: Timestamp.now(),
                });
            } else {
                await docRef.update({
                    availableCopies: Math.min(total, avail + 1),
                    issuedTo: avail + 1 >= total ? '' : d.issuedTo ?? '',
                    updatedAt: Timestamp.now(),
                });
            }

            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                book: { id, ...refreshed.data() },
            });
        } catch (error) {
            console.error('Library circulation error:', error);
            sendError(res, 'Unable to update book circulation', 500);
        }
    }
);

router.delete(
    '/library/:id',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('library')
                .doc(paramId(req.params.id));
            if (!(await docRef.get()).exists) {
                sendError(res, 'Book not found', 404);
                return;
            }
            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete book error:', error);
            sendError(res, 'Unable to delete book', 500);
        }
    }
);

// --- NOTICE BOARD ---
router.get(
    '/notices',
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
                .collection('notices')
                .orderBy('createdAt', 'desc')
                .get();

            res.status(200).json({
                success: true,
                notices: snap.docs.map((d) => ({
                    id: d.id,
                    ...d.data(),
                    createdAt:
                        d.data().createdAt?.toDate?.()?.toISOString?.() ?? null,
                })),
            });
        } catch (error) {
            console.error('List notices error:', error);
            sendError(res, 'Unable to load notices', 500);
        }
    }
);

router.post(
    '/notices',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = noticeSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid notice'
                );
                return;
            }

            const now = Timestamp.now();
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('notices')
                .doc();
            const payload = {
                ...parsed.data,
                schoolId,
                publishedBy: (req as AuthenticatedRequest).user?.uid ?? '',
                createdAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                notice: {
                    id: docRef.id,
                    ...payload,
                    createdAt: now.toDate().toISOString(),
                },
            });
        } catch (error) {
            console.error('Create notice error:', error);
            sendError(res, 'Unable to publish notice', 500);
        }
    }
);

router.delete(
    '/notices/:id',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('notices')
                .doc(paramId(req.params.id));
            if (!(await docRef.get()).exists) {
                sendError(res, 'Notice not found', 404);
                return;
            }
            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete notice error:', error);
            sendError(res, 'Unable to delete notice', 500);
        }
    }
);

// --- COMMUNICATION ---
router.get(
    '/communications',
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
                .collection('communications')
                .orderBy('sentAt', 'desc')
                .get();

            res.status(200).json({
                success: true,
                messages: snap.docs.map((d) => ({
                    id: d.id,
                    ...d.data(),
                    sentAt:
                        d.data().sentAt?.toDate?.()?.toISOString?.() ?? null,
                })),
            });
        } catch (error) {
            console.error('List communications error:', error);
            sendError(res, 'Unable to load communications', 500);
        }
    }
);

router.post(
    '/communications',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = communicationSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid message'
                );
                return;
            }

            const now = Timestamp.now();
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('communications')
                .doc();
            const payload = {
                ...parsed.data,
                schoolId,
                sentBy: (req as AuthenticatedRequest).user?.uid ?? '',
                sentAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                record: {
                    id: docRef.id,
                    ...payload,
                    sentAt: now.toDate().toISOString(),
                },
            });
        } catch (error) {
            console.error('Create communication error:', error);
            sendError(res, 'Unable to send message', 500);
        }
    }
);

export default router;
