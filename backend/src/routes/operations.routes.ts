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
import {
    buildAttendanceCsv,
    buildAttendanceSheetKey,
    queryAttendanceSheets,
    resolveAdminDisplayName,
} from '../utils/attendance-helpers.js';

const router = Router();

export const attendanceBatchSchema = z.object({
    date: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Date must be YYYY-MM-DD'),
    className: z.string().trim().min(1).max(60),
    section: z.string().trim().min(1).max(20),
    records: z
        .array(
            z.object({
                studentId: z.string().trim().min(1),
                studentName: z.string().trim().min(1),
                admissionNo: z.string().trim().min(1),
                status: z.enum(['Present', 'Absent', 'Late']),
            })
        )
        .min(1, 'At least one student record is required'),
});

export const feeInvoiceSchema = z.object({
    studentId: z.string().trim().optional().default(''),
    studentName: z.string().trim().min(1, 'Student name is required').max(120),
    admissionNo: z.string().trim().min(1, 'Admission No is required').max(60),
    feeTitle: z.string().trim().min(2, 'Fee title is required').max(120),
    amount: z.coerce.number().positive('Amount must be positive'),
    paidAmount: z.coerce.number().min(0).default(0),
    dueDate: z.string().trim().min(1, 'Due date is required').max(40),
    paymentMethod: z.string().trim().max(40).optional().default('Cash'),
});

export const feePaymentSchema = z.object({
    amountPaid: z.coerce.number().positive('Payment amount must be positive'),
    paymentMethod: z
        .enum(['Cash', 'UPI', 'Bank Transfer', 'Card', 'Cheque'])
        .default('Cash'),
});

export const examinationSchema = z.object({
    examName: z.string().trim().min(2).max(120),
    className: z.string().trim().min(1).max(60),
    subject: z.string().trim().min(1).max(80),
    examDate: z.string().trim().min(1).max(40),
    maxMarks: z.coerce.number().int().min(1).max(1000),
    passingMarks: z.coerce.number().int().min(0).max(1000),
});

export const examResultsSchema = z.object({
    results: z
        .array(
            z.object({
                studentName: z.string().trim().min(1),
                admissionNo: z.string().trim().min(1),
                marksObtained: z.coerce.number().min(0),
                grade: z.string().trim().max(12).optional().default(''),
                remarks: z.string().trim().max(120).optional().default(''),
            })
        )
        .min(1),
});

function sendError(res: Response, message: string, status = 400): void {
    res.status(status).json({ success: false, message });
}

function paramId(raw: string | string[] | undefined): string {
    return Array.isArray(raw) ? raw[0] ?? '' : raw ?? '';
}

// --- ATTENDANCE ---
router.get(
    '/attendance',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const ref = db
                .collection('schools')
                .doc(schoolId)
                .collection('attendance');

            const sheets = await queryAttendanceSheets(ref, {
                date: String(req.query.date ?? '').trim(),
                startDate: String(req.query.startDate ?? '').trim(),
                endDate: String(req.query.endDate ?? '').trim(),
                className: String(req.query.className ?? '').trim(),
                section: String(req.query.section ?? '').trim(),
                limit: 120,
            });

            res.status(200).json({ success: true, sheets });
        } catch (error) {
            console.error('List attendance error:', error);
            sendError(res, 'Unable to load attendance records', 500);
        }
    }
);

router.get(
    '/attendance/report',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const ref = db
                .collection('schools')
                .doc(schoolId)
                .collection('attendance');

            const date = String(req.query.date ?? '').trim();
            const startDate = String(req.query.startDate ?? '').trim();
            const endDate = String(req.query.endDate ?? '').trim();
            const className = String(req.query.className ?? '').trim();
            const section = String(req.query.section ?? '').trim();

            const sheets = await queryAttendanceSheets(ref, {
                date,
                startDate,
                endDate,
                className,
                section,
                limit: 365,
            });

            const csv = buildAttendanceCsv(sheets);
            const suffix = date
                ? date
                : startDate || endDate
                    ? `${startDate || 'start'}_to_${endDate || 'latest'}`
                    : 'recent';
            const filename = `attendance_report_${suffix.replace(/[^a-zA-Z0-9_-]/g, '_')}.csv`;

            res.setHeader('Content-Type', 'text/csv; charset=utf-8');
            res.setHeader(
                'Content-Disposition',
                `attachment; filename="${filename}"`
            );
            res.status(200).send(csv);
        } catch (error) {
            console.error('Download attendance report error:', error);
            sendError(res, 'Unable to generate attendance report', 500);
        }
    }
);

router.post(
    '/attendance/mark',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = attendanceBatchSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid attendance sheet'
                );
                return;
            }

            const { date, className, section, records } = parsed.data;
            const sheetId = buildAttendanceSheetKey(date, className, section);
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('attendance')
                .doc(sheetId);

            const authReq = req as AuthenticatedRequest;
            const payload = {
                date,
                className,
                section,
                records,
                schoolId,
                updatedBy: authReq.user?.uid ?? '',
                markedByUid: authReq.user?.uid ?? '',
                markedByName: resolveAdminDisplayName(authReq),
                markedByRole: 'school_admin',
                updatedAt: Timestamp.now(),
            };
            await docRef.set(payload, { merge: true });

            res.status(200).json({
                success: true,
                sheet: {
                    id: docRef.id,
                    ...payload,
                    updatedAt: payload.updatedAt.toDate().toISOString(),
                },
            });
        } catch (error) {
            console.error('Mark attendance error:', error);
            sendError(res, 'Unable to save attendance', 500);
        }
    }
);

// --- FEES & PAYMENTS ---
router.get(
    '/fees',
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
                .collection('fees')
                .orderBy('createdAt', 'desc')
                .get();

            const fees = snap.docs.map((d) => ({
                id: d.id,
                ...d.data(),
                createdAt:
                    d.data().createdAt?.toDate?.()?.toISOString?.() ?? null,
            }));
            res.status(200).json({ success: true, fees });
        } catch (error) {
            console.error('List fees error:', error);
            sendError(res, 'Unable to load fees', 500);
        }
    }
);

router.post(
    '/fees',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = feeInvoiceSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid fee record'
                );
                return;
            }

            const d = parsed.data;
            const cappedPaid = Math.min(d.paidAmount, d.amount);
            const status =
                cappedPaid >= d.amount
                    ? 'Paid'
                    : cappedPaid > 0
                      ? 'Partial'
                      : 'Pending';
            const receiptNo =
                cappedPaid > 0
                    ? `RCPT-${Date.now().toString().slice(-6)}`
                    : '';

            const now = Timestamp.now();
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('fees')
                .doc();
            const payload = {
                ...d,
                paidAmount: cappedPaid,
                status,
                receiptNo,
                schoolId,
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                fee: { id: docRef.id, ...payload },
            });
        } catch (error) {
            console.error('Create fee error:', error);
            sendError(res, 'Unable to save fee invoice', 500);
        }
    }
);

router.patch(
    '/fees/:id/pay',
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
            const parsed = feePaymentSchema.safeParse(req.body);
            if (!id || !parsed.success) {
                sendError(res, 'Invalid payment amount');
                return;
            }

            const docRef = db
                .collection('schools')
                .doc(schoolId)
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
            const nextPaid = Math.min(total, prevPaid + parsed.data.amountPaid);
            const status =
                nextPaid >= total
                    ? 'Paid'
                    : nextPaid > 0
                      ? 'Partial'
                      : 'Pending';
            const receiptNo =
                existing.receiptNo ||
                `RCPT-${Date.now().toString().slice(-6)}`;

            await docRef.update({
                paidAmount: nextPaid,
                status,
                paymentMethod: parsed.data.paymentMethod,
                receiptNo,
                updatedAt: Timestamp.now(),
            });

            res.status(200).json({
                success: true,
                fee: {
                    id,
                    ...existing,
                    paidAmount: nextPaid,
                    status,
                    paymentMethod: parsed.data.paymentMethod,
                    receiptNo,
                },
            });
        } catch (error) {
            console.error('Collect fee payment error:', error);
            sendError(res, 'Unable to record payment', 500);
        }
    }
);

router.delete(
    '/fees/:id',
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
                .collection('fees')
                .doc(id);
            if (!(await docRef.get()).exists) {
                sendError(res, 'Fee invoice not found', 404);
                return;
            }

            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete fee error:', error);
            sendError(res, 'Unable to delete fee invoice', 500);
        }
    }
);

// --- EXAMINATIONS & RESULTS ---
router.get(
    '/examinations',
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
                .collection('examinations')
                .orderBy('createdAt', 'desc')
                .get();

            const examinations = snap.docs.map((d) => ({
                id: d.id,
                ...d.data(),
            }));
            res.status(200).json({ success: true, examinations });
        } catch (error) {
            console.error('List examinations error:', error);
            sendError(res, 'Unable to load examinations', 500);
        }
    }
);

router.post(
    '/examinations',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = examinationSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid exam payload'
                );
                return;
            }
            if (parsed.data.passingMarks > parsed.data.maxMarks) {
                sendError(res, 'Passing marks cannot exceed max marks');
                return;
            }

            const now = Timestamp.now();
            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('examinations')
                .doc();
            const payload = {
                ...parsed.data,
                results: [],
                schoolId,
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                examination: { id: docRef.id, ...payload },
            });
        } catch (error) {
            console.error('Create examination error:', error);
            sendError(res, 'Unable to save examination', 500);
        }
    }
);

router.post(
    '/examinations/:id/results',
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
            const parsed = examResultsSchema.safeParse(req.body);
            if (!id || !parsed.success) {
                sendError(res, 'Invalid examination results');
                return;
            }

            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('examinations')
                .doc(id);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Examination not found', 404);
                return;
            }

            const maxMarks = Number(snap.data()?.maxMarks ?? 100);
            if (parsed.data.results.some((r) => r.marksObtained > maxMarks)) {
                sendError(res, `Marks cannot exceed max marks (${maxMarks})`);
                return;
            }

            await docRef.update({
                results: parsed.data.results,
                updatedAt: Timestamp.now(),
            });

            res.status(200).json({
                success: true,
                results: parsed.data.results,
            });
        } catch (error) {
            console.error('Save exam results error:', error);
            sendError(res, 'Unable to save exam results', 500);
        }
    }
);

router.delete(
    '/examinations/:id',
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
                .collection('examinations')
                .doc(id);
            if (!(await docRef.get()).exists) {
                sendError(res, 'Examination not found', 404);
                return;
            }

            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete exam error:', error);
            sendError(res, 'Unable to delete examination', 500);
        }
    }
);

export default router;
