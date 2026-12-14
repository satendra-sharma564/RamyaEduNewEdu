import { Router, type Response } from 'express';
import { Timestamp } from 'firebase-admin/firestore';
import { z } from 'zod';

import { db } from '../config/firebase.js';
import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';
import { resolveNonTeachingStaffContext } from '../utils/school-access.js';
import { libraryBookSchema } from './campus.routes.js';
import { feePaymentSchema } from './operations.routes.js';

const router = Router();

export const staffTransportStatusSchema = z.object({
    status: z.enum(['Active', 'Maintenance']),
});

export const staffLibraryCirculationSchema = z.object({
    action: z.enum(['issue', 'return']),
    borrower: z.string().trim().max(120).optional().default(''),
});

function sendError(res: Response, message: string, status = 400): void {
    res.status(status).json({ success: false, message });
}

function paramId(raw: string | string[] | undefined): string {
    return Array.isArray(raw) ? raw[0] ?? '' : raw ?? '';
}

function toIso(ts: unknown): string | null {
    if (
        ts &&
        typeof ts === 'object' &&
        'toDate' in ts &&
        typeof (ts as { toDate?: () => Date }).toDate === 'function'
    ) {
        return (ts as { toDate: () => Date }).toDate().toISOString();
    }
    return typeof ts === 'string' && ts ? ts : null;
}

export function isStaffVisibleNotice(audience: unknown): boolean {
    const val = String(audience ?? 'All').trim().toLowerCase();
    return val === 'all' || val === 'staff' || val === '';
}

export function computeFeePaymentResult(
    existingTotal: number,
    existingPaid: number,
    amountPaid: number,
    existingReceiptNo?: string
): { nextPaid: number; status: 'Paid' | 'Partial' | 'Pending'; receiptNo: string } {
    const nextPaid = Math.min(existingTotal, existingPaid + amountPaid);
    const status =
        nextPaid >= existingTotal
            ? 'Paid'
            : nextPaid > 0
              ? 'Partial'
              : 'Pending';
    const receiptNo =
        existingReceiptNo && existingReceiptNo.trim()
            ? existingReceiptNo.trim()
            : `RCPT-${Date.now().toString().slice(-6)}`;
    return { nextPaid, status, receiptNo };
}

// GET /api/staff-portal/dashboard
router.get(
    '/dashboard',
    verifyFirebaseToken,
    requireRole('non_teaching_staff'),
    async (req, res) => {
        try {
            const ctx = await resolveNonTeachingStaffContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const schoolRef = db.collection('schools').doc(ctx.schoolId);
            const [
                schoolSnap,
                transportSnap,
                librarySnap,
                feesSnap,
                noticesSnap,
                staffSnap,
            ] = await Promise.all([
                schoolRef.get(),
                schoolRef.collection('transport').get(),
                schoolRef.collection('library').get(),
                schoolRef.collection('fees').get(),
                schoolRef
                    .collection('notices')
                    .orderBy('createdAt', 'desc')
                    .limit(12)
                    .get(),
                schoolRef.collection('staff').get(),
            ]);

            const routes = transportSnap.docs.map((d) => ({
                id: d.id,
                ...d.data(),
            }));
            const activeRoutes = routes.filter(
                (r: Record<string, unknown>) =>
                    String(r.status ?? 'Active') === 'Active'
            ).length;
            const maintenanceRoutes = routes.length - activeRoutes;

            let totalBookCopies = 0;
            let availableBookCopies = 0;
            for (const doc of librarySnap.docs) {
                const d = doc.data();
                totalBookCopies += Number(d.totalCopies ?? 0);
                availableBookCopies += Number(d.availableCopies ?? 0);
            }

            let pendingInvoices = 0;
            let pendingFeeBalance = 0;
            for (const doc of feesSnap.docs) {
                const d = doc.data();
                const amount = Number(d.amount ?? 0);
                const paid = Number(d.paidAmount ?? 0);
                const due = Math.max(0, amount - paid);
                if (due > 0 || String(d.status ?? '') !== 'Paid') {
                    pendingInvoices++;
                    pendingFeeBalance += due;
                }
            }

            const recentNotices = noticesSnap.docs
                .map((d) => ({
                    id: d.id,
                    ...d.data(),
                    createdAt: toIso(d.data().createdAt),
                }))
                .filter((n: Record<string, unknown>) =>
                    isStaffVisibleNotice(n.audience)
                )
                .slice(0, 6);

            res.status(200).json({
                success: true,
                schoolName: String(
                    schoolSnap.data()?.name ||
                        schoolSnap.data()?.schoolName ||
                        'School'
                ),
                staffProfile: {
                    uid: ctx.uid,
                    staffId: ctx.staffId,
                    name: ctx.name,
                    email: ctx.email,
                    phone: ctx.phone ?? '',
                    employeeId: ctx.employeeId,
                    subjectOrDepartment: ctx.subjectOrDepartment,
                    roleCategory: ctx.roleCategory ?? 'Non-Teaching Staff',
                },
                summary: {
                    totalRoutes: routes.length,
                    activeRoutes,
                    maintenanceRoutes,
                    totalBookTitles: librarySnap.size,
                    totalBookCopies,
                    availableBookCopies,
                    pendingInvoices,
                    pendingFeeBalance,
                    totalStaffCount: staffSnap.size,
                    noticesCount: recentNotices.length,
                },
                recentNotices,
            });
        } catch (error) {
            console.error('Staff portal dashboard error:', error);
            sendError(res, 'Unable to load staff dashboard', 500);
        }
    }
);

// GET /api/staff-portal/transport
router.get(
    '/transport',
    verifyFirebaseToken,
    requireRole('non_teaching_staff'),
    async (req, res) => {
        try {
            const ctx = await resolveNonTeachingStaffContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const snap = await db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('transport')
                .orderBy('createdAt', 'desc')
                .get();

            res.status(200).json({
                success: true,
                routes: snap.docs.map((d) => ({ id: d.id, ...d.data() })),
            });
        } catch (error) {
            console.error('Staff transport error:', error);
            sendError(res, 'Unable to load transport routes', 500);
        }
    }
);

// PATCH /api/staff-portal/transport/:id/status
router.patch(
    '/transport/:id/status',
    verifyFirebaseToken,
    requireRole('non_teaching_staff'),
    async (req, res) => {
        try {
            const ctx = await resolveNonTeachingStaffContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const parsed = staffTransportStatusSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(res, 'Status must be Active or Maintenance');
                return;
            }

            const id = paramId(req.params.id);
            const docRef = db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('transport')
                .doc(id);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Route not found', 404);
                return;
            }

            await docRef.update({
                status: parsed.data.status,
                updatedAt: Timestamp.now(),
            });

            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                route: { id, ...refreshed.data() },
            });
        } catch (error) {
            console.error('Staff transport status update error:', error);
            sendError(res, 'Unable to update route status', 500);
        }
    }
);

// GET /api/staff-portal/library
router.get(
    '/library',
    verifyFirebaseToken,
    requireRole('non_teaching_staff'),
    async (req, res) => {
        try {
            const ctx = await resolveNonTeachingStaffContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const snap = await db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('library')
                .orderBy('createdAt', 'desc')
                .get();

            res.status(200).json({
                success: true,
                books: snap.docs.map((d) => ({ id: d.id, ...d.data() })),
            });
        } catch (error) {
            console.error('Staff library list error:', error);
            sendError(res, 'Unable to load library catalog', 500);
        }
    }
);

// POST /api/staff-portal/library
router.post(
    '/library',
    verifyFirebaseToken,
    requireRole('non_teaching_staff'),
    async (req, res) => {
        try {
            const ctx = await resolveNonTeachingStaffContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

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
                .doc(ctx.schoolId)
                .collection('library')
                .doc();
            const payload = {
                ...parsed.data,
                availableCopies: avail,
                schoolId: ctx.schoolId,
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                book: { id: docRef.id, ...payload },
            });
        } catch (error) {
            console.error('Staff create book error:', error);
            sendError(res, 'Unable to save book', 500);
        }
    }
);

// PATCH /api/staff-portal/library/:id/circulation
router.patch(
    '/library/:id/circulation',
    verifyFirebaseToken,
    requireRole('non_teaching_staff'),
    async (req, res) => {
        try {
            const ctx = await resolveNonTeachingStaffContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const parsed = staffLibraryCirculationSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(res, 'Action must be issue or return');
                return;
            }

            const id = paramId(req.params.id);
            const docRef = db
                .collection('schools')
                .doc(ctx.schoolId)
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

            if (parsed.data.action === 'issue') {
                if (avail <= 0) {
                    sendError(res, 'No copies available to issue');
                    return;
                }
                if (!parsed.data.borrower) {
                    sendError(res, 'Borrower name is required');
                    return;
                }
                await docRef.update({
                    availableCopies: avail - 1,
                    issuedTo: parsed.data.borrower,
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
            console.error('Staff library circulation error:', error);
            sendError(res, 'Unable to update book circulation', 500);
        }
    }
);

// GET /api/staff-portal/fees
router.get(
    '/fees',
    verifyFirebaseToken,
    requireRole('non_teaching_staff'),
    async (req, res) => {
        try {
            const ctx = await resolveNonTeachingStaffContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const snap = await db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('fees')
                .orderBy('createdAt', 'desc')
                .get();

            res.status(200).json({
                success: true,
                fees: snap.docs.map((d) => ({ id: d.id, ...d.data() })),
            });
        } catch (error) {
            console.error('Staff fees list error:', error);
            sendError(res, 'Unable to load fee invoices', 500);
        }
    }
);

// PATCH /api/staff-portal/fees/:id/pay
router.patch(
    '/fees/:id/pay',
    verifyFirebaseToken,
    requireRole('non_teaching_staff'),
    async (req, res) => {
        try {
            const ctx = await resolveNonTeachingStaffContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const id = paramId(req.params.id);
            const parsed = feePaymentSchema.safeParse(req.body);
            if (!id || !parsed.success) {
                sendError(res, 'Invalid payment amount');
                return;
            }

            const docRef = db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('fees')
                .doc(id);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Fee invoice not found', 404);
                return;
            }

            const existing = snap.data() ?? {};
            const total = Number(existing.amount ?? 0);
            const prevPaid = Number(existing.paidAmount ?? 0);
            const result = computeFeePaymentResult(
                total,
                prevPaid,
                parsed.data.amountPaid,
                typeof existing.receiptNo === 'string'
                    ? existing.receiptNo
                    : undefined
            );

            await docRef.update({
                paidAmount: result.nextPaid,
                status: result.status,
                paymentMethod: parsed.data.paymentMethod,
                receiptNo: result.receiptNo,
                collectedByUid: ctx.uid,
                collectedByName: ctx.name,
                updatedAt: Timestamp.now(),
            });

            res.status(200).json({
                success: true,
                fee: {
                    id,
                    ...existing,
                    paidAmount: result.nextPaid,
                    status: result.status,
                    paymentMethod: parsed.data.paymentMethod,
                    receiptNo: result.receiptNo,
                },
            });
        } catch (error) {
            console.error('Staff fee payment error:', error);
            sendError(res, 'Unable to record fee payment', 500);
        }
    }
);

// GET /api/staff-portal/notices
router.get(
    '/notices',
    verifyFirebaseToken,
    requireRole('non_teaching_staff'),
    async (req, res) => {
        try {
            const ctx = await resolveNonTeachingStaffContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const schoolRef = db.collection('schools').doc(ctx.schoolId);
            const [noticesSnap, staffSnap] = await Promise.all([
                schoolRef
                    .collection('notices')
                    .orderBy('createdAt', 'desc')
                    .get(),
                schoolRef
                    .collection('staff')
                    .orderBy('createdAt', 'desc')
                    .get(),
            ]);

            const notices = noticesSnap.docs
                .map((d) => ({
                    id: d.id,
                    ...d.data(),
                    createdAt: toIso(d.data().createdAt),
                }))
                .filter((n: Record<string, unknown>) =>
                    isStaffVisibleNotice(n.audience)
                );

            const staffDirectory = staffSnap.docs.map((d) => {
                const sd = d.data();
                return {
                    id: d.id,
                    name: String(sd.name ?? ''),
                    employeeId: String(sd.employeeId ?? ''),
                    roleCategory: String(sd.roleCategory ?? ''),
                    subjectOrDepartment: String(sd.subjectOrDepartment ?? ''),
                    phone: String(sd.phone ?? ''),
                    status: String(sd.status ?? 'Active'),
                };
            });

            res.status(200).json({
                success: true,
                notices,
                staffDirectory,
            });
        } catch (error) {
            console.error('Staff notices error:', error);
            sendError(res, 'Unable to load notices and directory', 500);
        }
    }
);

export default router;
