import { Router, type Response } from 'express';

import { db } from '../config/firebase.js';
import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';
import { resolveStudentContext } from '../utils/school-access.js';

const router = Router();

function sendError(res: Response, message: string, status = 400): void {
    res.status(status).json({ success: false, message });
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

export function matchesStudentRecord(
    record: Record<string, unknown>,
    studentId: string,
    admissionNo: string,
    studentName: string
): boolean {
    const recId = String(record.studentId ?? '').trim();
    if (recId && recId === studentId) return true;
    const recAdm = String(record.admissionNo ?? '').trim().toLowerCase();
    if (recAdm && admissionNo && recAdm === admissionNo.trim().toLowerCase()) {
        return true;
    }
    const recName = String(record.studentName ?? '').trim().toLowerCase();
    return Boolean(
        !recId && !recAdm && recName && recName === studentName.trim().toLowerCase()
    );
}

// GET /api/student-portal/dashboard
router.get(
    '/dashboard',
    verifyFirebaseToken,
    requireRole('student'),
    async (req, res) => {
        try {
            const ctx = await resolveStudentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const schoolRef = db.collection('schools').doc(ctx.schoolId);
            const [
                schoolSnap,
                attendanceSnap,
                feesSnap,
                examsSnap,
                timetableSnap,
                noticesSnap,
            ] = await Promise.all([
                schoolRef.get(),
                schoolRef
                    .collection('attendance')
                    .orderBy('date', 'desc')
                    .limit(60)
                    .get(),
                schoolRef.collection('fees').get(),
                schoolRef.collection('examinations').get(),
                schoolRef.collection('timetable').get(),
                schoolRef
                    .collection('notices')
                    .orderBy('createdAt', 'desc')
                    .limit(12)
                    .get(),
            ]);

            let presentDays = 0;
            let totalMarkedDays = 0;
            for (const doc of attendanceSnap.docs) {
                const records = Array.isArray(doc.data().records)
                    ? doc.data().records
                    : [];
                const match = records.find((r: Record<string, unknown>) =>
                    matchesStudentRecord(
                        r,
                        ctx.studentId,
                        ctx.admissionNo,
                        ctx.name
                    )
                );
                if (match) {
                    totalMarkedDays++;
                    if (match.status === 'Present' || match.status === 'Late') {
                        presentDays++;
                    }
                }
            }

            let pendingFeesAmount = 0;
            let paidFeesAmount = 0;
            for (const doc of feesSnap.docs) {
                const d = doc.data();
                if (
                    matchesStudentRecord(
                        d,
                        ctx.studentId,
                        ctx.admissionNo,
                        ctx.name
                    )
                ) {
                    const amount = Number(d.amount ?? 0);
                    const paid = Number(d.paidAmount ?? 0);
                    paidFeesAmount += paid;
                    if (amount > paid) pendingFeesAmount += amount - paid;
                }
            }

            const classExams = examsSnap.docs.filter(
                (d) =>
                    String(d.data().className ?? '').trim().toLowerCase() ===
                    ctx.className.trim().toLowerCase()
            );

            const classTimetableCount = timetableSnap.docs.filter((d) => {
                const data = d.data();
                return (
                    String(data.className ?? '').trim().toLowerCase() ===
                        ctx.className.trim().toLowerCase() &&
                    String(data.section ?? '').trim().toLowerCase() ===
                        ctx.section.trim().toLowerCase()
                );
            }).length;

            const recentNotices = noticesSnap.docs
                .map((d) => ({
                    id: d.id,
                    title: String(d.data().title ?? ''),
                    description: String(d.data().description ?? ''),
                    audience: String(d.data().audience ?? 'All'),
                    priority: String(d.data().priority ?? 'Normal'),
                    createdAt: toIso(d.data().createdAt),
                }))
                .filter(
                    (n) => n.audience === 'All' || n.audience === 'Students'
                )
                .slice(0, 5);

            const school = schoolSnap.data() ?? {};

            res.status(200).json({
                success: true,
                dashboard: {
                    student: {
                        uid: ctx.uid,
                        studentId: ctx.studentId,
                        name: ctx.name,
                        email: ctx.email,
                        admissionNo: ctx.admissionNo,
                        className: ctx.className,
                        section: ctx.section,
                    },
                    school: {
                        schoolId: ctx.schoolId,
                        name: String(school.name || school.schoolName || ''),
                        schoolCode: String(school.schoolCode ?? ctx.schoolId),
                    },
                    attendancePercent:
                        totalMarkedDays > 0
                            ? Math.round((presentDays / totalMarkedDays) * 1000) /
                              10
                            : 0,
                    presentDays,
                    totalMarkedDays,
                    pendingFeesAmount,
                    paidFeesAmount,
                    examsCount: classExams.length,
                    timetableCount: classTimetableCount,
                    recentNotices,
                },
            });
        } catch (error) {
            console.error('Student dashboard error:', error);
            sendError(res, 'Unable to load student dashboard', 500);
        }
    }
);

// GET /api/student-portal/attendance
router.get(
    '/attendance',
    verifyFirebaseToken,
    requireRole('student'),
    async (req, res) => {
        try {
            const ctx = await resolveStudentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const snap = await db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('attendance')
                .orderBy('date', 'desc')
                .limit(90)
                .get();

            const records: Array<Record<string, unknown>> = [];
            for (const doc of snap.docs) {
                const d = doc.data();
                const sheetRecords = Array.isArray(d.records) ? d.records : [];
                const match = sheetRecords.find((r: Record<string, unknown>) =>
                    matchesStudentRecord(
                        r,
                        ctx.studentId,
                        ctx.admissionNo,
                        ctx.name
                    )
                );
                if (match) {
                    records.push({
                        id: doc.id,
                        date: String(d.date ?? ''),
                        className: String(d.className ?? ctx.className),
                        section: String(d.section ?? ctx.section),
                        status: String(match.status ?? 'Present'),
                    });
                }
            }

            res.status(200).json({ success: true, records });
        } catch (error) {
            console.error('Student attendance error:', error);
            sendError(res, 'Unable to load attendance history', 500);
        }
    }
);

// GET /api/student-portal/fees
router.get(
    '/fees',
    verifyFirebaseToken,
    requireRole('student'),
    async (req, res) => {
        try {
            const ctx = await resolveStudentContext(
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

            const fees = snap.docs
                .map((d) => ({ id: d.id, ...d.data() }))
                .filter((d) =>
                    matchesStudentRecord(
                        d as Record<string, unknown>,
                        ctx.studentId,
                        ctx.admissionNo,
                        ctx.name
                    )
                );

            res.status(200).json({ success: true, fees });
        } catch (error) {
            console.error('Student fees error:', error);
            sendError(res, 'Unable to load fee invoices', 500);
        }
    }
);

// GET /api/student-portal/results
router.get(
    '/results',
    verifyFirebaseToken,
    requireRole('student'),
    async (req, res) => {
        try {
            const ctx = await resolveStudentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const snap = await db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('examinations')
                .orderBy('createdAt', 'desc')
                .get();

            const results = snap.docs
                .filter(
                    (d) =>
                        String(d.data().className ?? '').trim().toLowerCase() ===
                        ctx.className.trim().toLowerCase()
                )
                .map((d) => {
                    const data = d.data();
                    const entries = Array.isArray(data.results)
                        ? data.results
                        : [];
                    const mine = entries.find((r: Record<string, unknown>) =>
                        matchesStudentRecord(
                            r,
                            ctx.studentId,
                            ctx.admissionNo,
                            ctx.name
                        )
                    );
                    return {
                        id: d.id,
                        examName: String(data.examName ?? ''),
                        className: String(data.className ?? ''),
                        subject: String(data.subject ?? ''),
                        examDate: String(data.examDate ?? ''),
                        maxMarks: Number(data.maxMarks ?? 100),
                        passingMarks: Number(data.passingMarks ?? 33),
                        marksObtained:
                            mine !== undefined
                                ? Number(mine.marksObtained ?? 0)
                                : null,
                        remarks: mine ? String(mine.remarks ?? '') : 'Pending',
                    };
                });

            res.status(200).json({ success: true, results });
        } catch (error) {
            console.error('Student results error:', error);
            sendError(res, 'Unable to load exam results', 500);
        }
    }
);

// GET /api/student-portal/timetable
router.get(
    '/timetable',
    verifyFirebaseToken,
    requireRole('student'),
    async (req, res) => {
        try {
            const ctx = await resolveStudentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const snap = await db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('timetable')
                .get();

            const slots = snap.docs
                .map((d) => ({ id: d.id, ...d.data() }))
                .filter((d: Record<string, unknown>) => {
                    const clsMatch =
                        String(d.className ?? '').trim().toLowerCase() ===
                        ctx.className.trim().toLowerCase();
                    const secVal = String(d.section ?? '').trim().toLowerCase();
                    const secMatch =
                        !secVal ||
                        secVal === ctx.section.trim().toLowerCase();
                    return clsMatch && secMatch;
                })
                .sort(
                    (a: Record<string, unknown>, b: Record<string, unknown>) =>
                        Number(a.periodNumber ?? 0) -
                        Number(b.periodNumber ?? 0)
                );

            res.status(200).json({ success: true, slots });
        } catch (error) {
            console.error('Student timetable error:', error);
            sendError(res, 'Unable to load timetable', 500);
        }
    }
);

// GET /api/student-portal/notices
router.get(
    '/notices',
    verifyFirebaseToken,
    requireRole('student'),
    async (req, res) => {
        try {
            const ctx = await resolveStudentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const snap = await db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('notices')
                .orderBy('createdAt', 'desc')
                .get();

            const notices = snap.docs
                .map((d) => ({
                    id: d.id,
                    ...d.data(),
                    createdAt: toIso(d.data().createdAt),
                }))
                .filter((n: Record<string, unknown>) => {
                    const aud = String(n.audience ?? 'All');
                    return aud === 'All' || aud === 'Students';
                });

            res.status(200).json({ success: true, notices });
        } catch (error) {
            console.error('Student notices error:', error);
            sendError(res, 'Unable to load notices', 500);
        }
    }
);

export default router;
