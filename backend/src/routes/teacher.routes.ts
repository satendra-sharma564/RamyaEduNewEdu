import { Router, type Response } from 'express';
import { Timestamp } from 'firebase-admin/firestore';

import { db } from '../config/firebase.js';
import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';
import { resolveTeacherContext } from '../utils/school-access.js';
import {
    buildAttendanceSheetKey,
    queryAttendanceSheets,
} from '../utils/attendance-helpers.js';
import {
    attendanceBatchSchema,
    examResultsSchema,
} from './operations.routes.js';

const router = Router();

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

// GET /api/teacher/dashboard - Live teacher dashboard overview
router.get(
    '/dashboard',
    verifyFirebaseToken,
    requireRole('teacher'),
    async (req, res) => {
        try {
            const ctx = await resolveTeacherContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const schoolRef = db.collection('schools').doc(ctx.schoolId);
            const rawDate = String(req.query.date ?? '').trim();
            const now = new Date();
            const localIso = `${now.getFullYear()}-${String(
                now.getMonth() + 1
            ).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
            const todayIso = /^\d{4}-\d{2}-\d{2}$/.test(rawDate)
                ? rawDate
                : localIso;

            const [
                schoolSnap,
                classesSnap,
                studentsSnap,
                attendanceSnap,
                examsSnap,
                timetableSnap,
                noticesSnap,
            ] = await Promise.all([
                schoolRef.get(),
                schoolRef.collection('classes').get(),
                schoolRef.collection('students').get(),
                schoolRef
                    .collection('attendance')
                    .where('date', '==', todayIso)
                    .get(),
                schoolRef.collection('examinations').get(),
                schoolRef.collection('timetable').get(),
                schoolRef
                    .collection('notices')
                    .orderBy('createdAt', 'desc')
                    .limit(10)
                    .get(),
            ]);

            const teacherNameLower = ctx.name.trim().toLowerCase();
            const assignedClasses = classesSnap.docs.filter((d) =>
                String(d.data().classTeacherName ?? '')
                    .trim()
                    .toLowerCase()
                    .includes(teacherNameLower)
            ).length;

            let markedToday = 0;
            let presentToday = 0;
            for (const doc of attendanceSnap.docs) {
                const records = Array.isArray(doc.data().records)
                    ? doc.data().records
                    : [];
                for (const rec of records) {
                    markedToday++;
                    if (rec?.status === 'Present' || rec?.status === 'Late') {
                        presentToday++;
                    }
                }
            }

            const teacherSlots = timetableSnap.docs
                .map((d) => ({ id: d.id, ...d.data() }))
                .filter((s: Record<string, unknown>) =>
                    teacherNameLower
                        ? String(s.teacherName ?? '')
                              .trim()
                              .toLowerCase()
                              .includes(teacherNameLower)
                        : false
                );

            const notices = noticesSnap.docs
                .map((d) => ({
                    id: d.id,
                    title: String(d.data().title ?? ''),
                    description: String(d.data().description ?? ''),
                    audience: String(d.data().audience ?? 'All'),
                    priority: String(d.data().priority ?? 'Normal'),
                    createdAt: toIso(d.data().createdAt),
                }))
                .filter(
                    (n) => n.audience === 'All' || n.audience === 'Teachers'
                )
                .slice(0, 5);

            const school = schoolSnap.data() ?? {};

            res.status(200).json({
                success: true,
                dashboard: {
                    teacher: {
                        uid: ctx.uid,
                        name: ctx.name,
                        email: ctx.email,
                        employeeId: ctx.employeeId,
                        subjectOrDepartment: ctx.subjectOrDepartment,
                    },
                    school: {
                        schoolId: ctx.schoolId,
                        name: String(school.name || school.schoolName || ''),
                        schoolCode: String(school.schoolCode ?? ctx.schoolId),
                        phone: String(school.phone ?? ''),
                        email: String(school.email ?? ''),
                    },
                    totalClasses: classesSnap.size,
                    assignedClasses,
                    totalStudents: studentsSnap.size,
                    markedAttendanceToday: markedToday,
                    presentToday,
                    attendancePercent:
                        markedToday > 0
                            ? Math.round((presentToday / markedToday) * 1000) /
                              10
                            : 0,
                    totalExams: examsSnap.size,
                    myTimetableCount:
                        teacherSlots.length > 0
                            ? teacherSlots.length
                            : timetableSnap.size,
                    recentNotices: notices,
                },
            });
        } catch (error) {
            console.error('Teacher dashboard error:', error);
            sendError(res, 'Unable to load teacher dashboard', 500);
        }
    }
);

// GET /api/teacher/classes - School classes & student roster
router.get(
    '/classes',
    verifyFirebaseToken,
    requireRole('teacher'),
    async (req, res) => {
        try {
            const ctx = await resolveTeacherContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const schoolRef = db.collection('schools').doc(ctx.schoolId);
            const [classesSnap, studentsSnap] = await Promise.all([
                schoolRef.collection('classes').orderBy('className').get(),
                schoolRef.collection('students').orderBy('name').get(),
            ]);

            const teacherLower = ctx.name.trim().toLowerCase();
            const classes = classesSnap.docs.map((d) => {
                const data = d.data();
                return {
                    id: d.id,
                    ...data,
                    assignedToMe: Boolean(teacherLower)
                        ? String(data.classTeacherName ?? '')
                              .trim()
                              .toLowerCase()
                              .includes(teacherLower)
                        : false,
                };
            });

            const students = studentsSnap.docs.map((d) => ({
                id: d.id,
                name: d.data().name ?? '',
                admissionNo: d.data().admissionNo ?? '',
                className: d.data().className ?? '',
                section: d.data().section ?? '',
                phone: d.data().phone ?? '',
                status: d.data().status ?? 'Active',
            }));

            res.status(200).json({ success: true, classes, students });
        } catch (error) {
            console.error('Teacher classes error:', error);
            sendError(res, 'Unable to load classes & students', 500);
        }
    }
);

// GET & POST /api/teacher/attendance
router.get(
    '/attendance',
    verifyFirebaseToken,
    requireRole('teacher'),
    async (req, res) => {
        try {
            const ctx = await resolveTeacherContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const ref = db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('attendance');

            const sheets = await queryAttendanceSheets(ref, {
                date: String(req.query.date ?? '').trim(),
                startDate: String(req.query.startDate ?? '').trim(),
                endDate: String(req.query.endDate ?? '').trim(),
                className: String(req.query.className ?? '').trim(),
                section: String(req.query.section ?? '').trim(),
                limit: 60,
            });

            res.status(200).json({
                success: true,
                sheets,
            });
        } catch (error) {
            console.error('Teacher list attendance error:', error);
            sendError(res, 'Unable to load attendance', 500);
        }
    }
);

router.post(
    '/attendance/mark',
    verifyFirebaseToken,
    requireRole('teacher'),
    async (req, res) => {
        try {
            const ctx = await resolveTeacherContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const parsed = attendanceBatchSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid attendance batch'
                );
                return;
            }

            const key = buildAttendanceSheetKey(
                parsed.data.date,
                parsed.data.className,
                parsed.data.section
            );

            const docRef = db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('attendance')
                .doc(key);

            const payload = {
                ...parsed.data,
                schoolId: ctx.schoolId,
                markedByUid: ctx.uid,
                markedByName: ctx.name,
                markedByRole: 'teacher',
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
            console.error('Teacher mark attendance error:', error);
            sendError(res, 'Unable to save attendance', 500);
        }
    }
);

// GET /api/teacher/examinations & POST /results
router.get(
    '/examinations',
    verifyFirebaseToken,
    requireRole('teacher'),
    async (req, res) => {
        try {
            const ctx = await resolveTeacherContext(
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

            res.status(200).json({
                success: true,
                examinations: snap.docs.map((d) => ({ id: d.id, ...d.data() })),
            });
        } catch (error) {
            console.error('Teacher exams error:', error);
            sendError(res, 'Unable to load examinations', 500);
        }
    }
);

router.post(
    '/examinations/:id/results',
    verifyFirebaseToken,
    requireRole('teacher'),
    async (req, res) => {
        try {
            const ctx = await resolveTeacherContext(
                req as AuthenticatedRequest,
                res
            );
            if (!ctx) return;

            const id = paramId(req.params.id);
            const parsed = examResultsSchema.safeParse(req.body);
            if (!id || !parsed.success) {
                sendError(res, 'Invalid examination results');
                return;
            }

            const docRef = db
                .collection('schools')
                .doc(ctx.schoolId)
                .collection('examinations')
                .doc(id);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Examination not found', 404);
                return;
            }

            await docRef.update({
                results: parsed.data.results,
                updatedByUid: ctx.uid,
                updatedAt: Timestamp.now(),
            });

            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                examination: { id, ...refreshed.data() },
            });
        } catch (error) {
            console.error('Teacher save marks error:', error);
            sendError(res, 'Unable to save examination marks', 500);
        }
    }
);

// GET /api/teacher/timetable
router.get(
    '/timetable',
    verifyFirebaseToken,
    requireRole('teacher'),
    async (req, res) => {
        try {
            const ctx = await resolveTeacherContext(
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
                .sort(
                    (a: Record<string, unknown>, b: Record<string, unknown>) =>
                        Number(a.periodNumber ?? 0) -
                        Number(b.periodNumber ?? 0)
                );

            res.status(200).json({
                success: true,
                slots,
            });
        } catch (error) {
            console.error('Teacher timetable error:', error);
            sendError(res, 'Unable to load timetable', 500);
        }
    }
);

// GET /api/teacher/notices
router.get(
    '/notices',
    verifyFirebaseToken,
    requireRole('teacher'),
    async (req, res) => {
        try {
            const ctx = await resolveTeacherContext(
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
                    return aud === 'All' || aud === 'Teachers';
                });

            res.status(200).json({ success: true, notices });
        } catch (error) {
            console.error('Teacher notices error:', error);
            sendError(res, 'Unable to load notices', 500);
        }
    }
);

export default router;
