import { Router, type Response } from 'express';

import { db } from '../config/firebase.js';
import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';
import {
    resolveParentContext,
    type ParentChildSummary,
} from '../utils/school-access.js';
import { matchesStudentRecord } from './student-portal.routes.js';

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

export function resolveSelectedChild(
    children: ParentChildSummary[],
    requestedStudentId?: string
): ParentChildSummary | null {
    if (children.length === 0) return null;
    const reqId = (requestedStudentId ?? '').trim();
    if (!reqId) return children[0] ?? null;
    return children.find((c) => c.studentId === reqId) ?? null;
}

// GET /api/parent-portal/dashboard
router.get(
    '/dashboard',
    verifyFirebaseToken,
    requireRole('parent'),
    async (req, res) => {
        try {
            const ctx = await resolveParentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const requestedChildId = String(req.query.studentId ?? '').trim();
            const child = resolveSelectedChild(ctx.children, requestedChildId);
            if (!child) {
                sendError(res, 'Requested student is not linked to your account', 403);
                return;
            }

            const schoolRef = db.collection('schools').doc(ctx.schoolId);
            const [
                schoolSnap,
                attendanceSnap,
                feesSnap,
                examsSnap,
                noticesSnap,
                commsSnap,
            ] = await Promise.all([
                schoolRef.get(),
                schoolRef
                    .collection('attendance')
                    .orderBy('date', 'desc')
                    .limit(60)
                    .get(),
                schoolRef.collection('fees').get(),
                schoolRef.collection('examinations').get(),
                schoolRef
                    .collection('notices')
                    .orderBy('createdAt', 'desc')
                    .limit(12)
                    .get(),
                schoolRef
                    .collection('communications')
                    .orderBy('sentAt', 'desc')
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
                        child.studentId,
                        child.admissionNo,
                        child.name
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
                        child.studentId,
                        child.admissionNo,
                        child.name
                    )
                ) {
                    const amount = Number(d.amount ?? 0);
                    const paid = Number(d.paidAmount ?? 0);
                    paidFeesAmount += paid;
                    if (amount > paid) pendingFeesAmount += amount - paid;
                }
            }

            const examsCount = examsSnap.docs.filter(
                (d) =>
                    String(d.data().className ?? '').trim().toLowerCase() ===
                    child.className.trim().toLowerCase()
            ).length;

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
                    (n) => n.audience === 'All' || n.audience === 'Parents'
                )
                .slice(0, 5);

            const recentCommunications = commsSnap.docs
                .map((d) => ({
                    id: d.id,
                    subject: String(d.data().subject ?? ''),
                    message: String(d.data().message ?? ''),
                    recipientGroup: String(d.data().recipientGroup ?? ''),
                    channel: String(d.data().channel ?? 'In-App'),
                    targetClass: String(d.data().targetClass ?? ''),
                    sentAt: toIso(d.data().sentAt),
                }))
                .filter(
                    (c) =>
                        c.recipientGroup === 'All Parents' ||
                        (c.recipientGroup === 'Class Specific' &&
                            c.targetClass
                                .toLowerCase()
                                .includes(child.className.toLowerCase()))
                )
                .slice(0, 5);

            const school = schoolSnap.data() ?? {};

            res.status(200).json({
                success: true,
                dashboard: {
                    parent: {
                        uid: ctx.uid,
                        name: ctx.name,
                        email: ctx.email,
                    },
                    school: {
                        schoolId: ctx.schoolId,
                        name: String(school.name || school.schoolName || ''),
                        schoolCode: String(school.schoolCode ?? ctx.schoolId),
                        phone: String(school.phone ?? ''),
                    },
                    children: ctx.children,
                    selectedChild: child,
                    attendancePercent:
                        totalMarkedDays > 0
                            ? Math.round((presentDays / totalMarkedDays) * 1000) /
                              10
                            : 0,
                    presentDays,
                    totalMarkedDays,
                    pendingFeesAmount,
                    paidFeesAmount,
                    examsCount,
                    recentNotices,
                    recentCommunications,
                },
            });
        } catch (error) {
            console.error('Parent dashboard error:', error);
            sendError(res, 'Unable to load parent dashboard', 500);
        }
    }
);

// GET /api/parent-portal/attendance
router.get(
    '/attendance',
    verifyFirebaseToken,
    requireRole('parent'),
    async (req, res) => {
        try {
            const ctx = await resolveParentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const child = resolveSelectedChild(
                ctx.children,
                String(req.query.studentId ?? '')
            );
            if (!child) {
                sendError(res, 'Requested student is not linked to your account', 403);
                return;
            }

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
                        child.studentId,
                        child.admissionNo,
                        child.name
                    )
                );
                if (match) {
                    records.push({
                        id: doc.id,
                        date: String(d.date ?? ''),
                        className: String(d.className ?? child.className),
                        section: String(d.section ?? child.section),
                        status: String(match.status ?? 'Present'),
                    });
                }
            }

            res.status(200).json({ success: true, records });
        } catch (error) {
            console.error('Parent attendance error:', error);
            sendError(res, 'Unable to load attendance history', 500);
        }
    }
);

// GET /api/parent-portal/fees
router.get(
    '/fees',
    verifyFirebaseToken,
    requireRole('parent'),
    async (req, res) => {
        try {
            const ctx = await resolveParentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const child = resolveSelectedChild(
                ctx.children,
                String(req.query.studentId ?? '')
            );
            if (!child) {
                sendError(res, 'Requested student is not linked to your account', 403);
                return;
            }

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
                        child.studentId,
                        child.admissionNo,
                        child.name
                    )
                );

            res.status(200).json({ success: true, fees });
        } catch (error) {
            console.error('Parent fees error:', error);
            sendError(res, 'Unable to load fee invoices', 500);
        }
    }
);

// GET /api/parent-portal/results
router.get(
    '/results',
    verifyFirebaseToken,
    requireRole('parent'),
    async (req, res) => {
        try {
            const ctx = await resolveParentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const child = resolveSelectedChild(
                ctx.children,
                String(req.query.studentId ?? '')
            );
            if (!child) {
                sendError(res, 'Requested student is not linked to your account', 403);
                return;
            }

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
                        child.className.trim().toLowerCase()
                )
                .map((d) => {
                    const data = d.data();
                    const entries = Array.isArray(data.results)
                        ? data.results
                        : [];
                    const mine = entries.find((r: Record<string, unknown>) =>
                        matchesStudentRecord(
                            r,
                            child.studentId,
                            child.admissionNo,
                            child.name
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
            console.error('Parent results error:', error);
            sendError(res, 'Unable to load exam results', 500);
        }
    }
);

// GET /api/parent-portal/notices
router.get(
    '/notices',
    verifyFirebaseToken,
    requireRole('parent'),
    async (req, res) => {
        try {
            const ctx = await resolveParentContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const child = resolveSelectedChild(
                ctx.children,
                String(req.query.studentId ?? '')
            );

            const [noticesSnap, commsSnap] = await Promise.all([
                db
                    .collection('schools')
                    .doc(ctx.schoolId)
                    .collection('notices')
                    .orderBy('createdAt', 'desc')
                    .get(),
                db
                    .collection('schools')
                    .doc(ctx.schoolId)
                    .collection('communications')
                    .orderBy('sentAt', 'desc')
                    .get(),
            ]);

            const notices = noticesSnap.docs
                .map((d) => ({
                    id: d.id,
                    ...d.data(),
                    createdAt: toIso(d.data().createdAt),
                }))
                .filter((n: Record<string, unknown>) => {
                    const aud = String(n.audience ?? 'All');
                    return aud === 'All' || aud === 'Parents';
                });

            const communications = commsSnap.docs
                .map((d) => ({
                    id: d.id,
                    ...d.data(),
                    sentAt: toIso(d.data().sentAt),
                }))
                .filter((c: Record<string, unknown>) => {
                    const grp = String(c.recipientGroup ?? '');
                    if (grp === 'All Parents') return true;
                    if (grp === 'Class Specific' && child) {
                        return String(c.targetClass ?? '')
                            .toLowerCase()
                            .includes(child.className.toLowerCase());
                    }
                    return false;
                });

            res.status(200).json({ success: true, notices, communications });
        } catch (error) {
            console.error('Parent notices error:', error);
            sendError(res, 'Unable to load notices & updates', 500);
        }
    }
);

export default router;
