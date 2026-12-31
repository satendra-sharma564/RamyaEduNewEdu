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
import { dedupeAndSerializeSheets } from '../utils/attendance-helpers.js';

const router = Router();

export const schoolSettingsSchema = z.object({
    academicYear: z.string().trim().min(4).max(30),
    schoolTiming: z.string().trim().min(3).max(80),
    attendanceMode: z.enum(['Daily', 'Period-Wise']),
    currencySymbol: z.string().trim().min(1).max(8),
    receiptPrefix: z.string().trim().min(1).max(20),
    principalName: z.string().trim().max(120).optional().default(''),
    phone: z.string().trim().min(7).max(20).optional(),
    address: z.string().trim().min(5).max(300).optional(),
    website: z.string().trim().url().optional().or(z.literal('')),
});

function sendError(res: Response, message: string, status = 400): void {
    res.status(status).json({ success: false, message });
}

// GET /api/school-admin/overview - Live school Firestore counts & recent items
router.get(
    '/overview',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const schoolRef = db.collection('schools').doc(schoolId);
            const rawDate = String(req.query.date ?? '').trim();
            const now = new Date();
            const localIso = `${now.getFullYear()}-${String(
                now.getMonth() + 1
            ).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
            const todayIso = /^\d{4}-\d{2}-\d{2}$/.test(rawDate)
                ? rawDate
                : localIso;

            const [
                studentsSnap,
                staffSnap,
                classesSnap,
                feesSnap,
                attendanceSnap,
                noticesSnap,
                docsSnap,
            ] = await Promise.all([
                schoolRef.collection('students').get(),
                schoolRef.collection('staff').get(),
                schoolRef.collection('classes').get(),
                schoolRef.collection('fees').get(),
                schoolRef
                    .collection('attendance')
                    .where('date', '==', todayIso)
                    .get(),
                schoolRef
                    .collection('notices')
                    .orderBy('createdAt', 'desc')
                    .limit(5)
                    .get(),
                schoolRef
                    .collection('documents')
                    .orderBy('uploadedAt', 'desc')
                    .limit(3)
                    .get(),
            ]);

            const totalStudents = studentsSnap.size;
            const activeStudents = studentsSnap.docs.filter(
                (d) => String(d.data().status ?? 'Active') === 'Active'
            ).length;
            const totalTeachers = staffSnap.docs.filter(
                (d) =>
                    String(d.data().roleCategory ?? 'Teacher') === 'Teacher'
            ).length;
            const totalStaff = staffSnap.size;
            const totalClasses = classesSnap.size;

            let pendingFeesAmount = 0;
            for (const doc of feesSnap.docs) {
                const data = doc.data();
                const amount = Number(data.amount ?? 0);
                const paid = Number(data.paidAmount ?? 0);
                if (amount > paid) {
                    pendingFeesAmount += amount - paid;
                }
            }

            const dedupedSheets = dedupeAndSerializeSheets(
                attendanceSnap.docs.map((doc) => ({
                    id: doc.id,
                    data: doc.data() as Record<string, unknown>,
                }))
            );

            let presentCount = 0;
            let markedCount = 0;
            for (const sheet of dedupedSheets) {
                for (const rec of sheet.records) {
                    markedCount++;
                    if (rec.status === 'Present' || rec.status === 'Late') {
                        presentCount++;
                    }
                }
            }

            const attendancePercent =
                markedCount > 0
                    ? Math.round((presentCount / markedCount) * 1000) / 10
                    : 0;

            const recentActivities: Array<{
                title: string;
                category: string;
                timestamp: string | null;
            }> = [];

            const toIso = (ts: unknown): string | null => {
                if (
                    ts &&
                    typeof ts === 'object' &&
                    'toDate' in ts &&
                    typeof (ts as { toDate?: () => Date }).toDate === 'function'
                ) {
                    return (ts as { toDate: () => Date }).toDate().toISOString();
                }
                return typeof ts === 'string' && ts ? ts : null;
            };

            for (const doc of studentsSnap.docs) {
                const d = doc.data();
                recentActivities.push({
                    title: `Student: ${String(d.name ?? '')} (${String(
                        d.className ?? ''
                    )} ${String(d.section ?? '')})`.trim(),
                    category: 'Student',
                    timestamp: toIso(d.updatedAt ?? d.createdAt),
                });
            }

            for (const doc of staffSnap.docs) {
                const d = doc.data();
                recentActivities.push({
                    title: `${String(
                        d.roleCategory ?? 'Teacher'
                    )}: ${String(d.name ?? '')}`,
                    category: 'Staff',
                    timestamp: toIso(d.createdAt),
                });
            }

            for (const doc of feesSnap.docs) {
                const d = doc.data();
                recentActivities.push({
                    title: `Fee ${String(d.status ?? 'Pending')}: ${String(
                        d.studentName ?? ''
                    )} (${String(d.title ?? '')})`,
                    category: 'Fee',
                    timestamp: toIso(d.updatedAt ?? d.createdAt),
                });
            }

            for (const doc of noticesSnap.docs) {
                const d = doc.data();
                recentActivities.push({
                    title: `Notice: ${String(d.title ?? '')}`,
                    category: 'Notice',
                    timestamp: toIso(d.createdAt),
                });
            }

            for (const doc of docsSnap.docs) {
                const d = doc.data();
                recentActivities.push({
                    title: `Document uploaded: ${String(d.name ?? '')}`,
                    category: 'Document',
                    timestamp: toIso(d.uploadedAt),
                });
            }

            recentActivities.sort((a, b) =>
                (b.timestamp ?? '').localeCompare(a.timestamp ?? '')
            );

            res.status(200).json({
                success: true,
                overview: {
                    totalStudents,
                    activeStudents,
                    totalTeachers,
                    totalStaff,
                    totalClasses,
                    attendancePercent,
                    markedAttendanceToday: markedCount,
                    presentToday: presentCount,
                    pendingFeesAmount,
                    noticesCount: noticesSnap.size,
                    recentActivities: recentActivities.slice(0, 8),
                },
            });
        } catch (error) {
            console.error('School overview error:', error);
            sendError(res, 'Unable to load school dashboard overview', 500);
        }
    }
);

// GET /api/school-settings
router.get(
    '/settings',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const schoolRef = db.collection('schools').doc(schoolId);
            const [schoolSnap, settingsSnap] = await Promise.all([
                schoolRef.get(),
                schoolRef.collection('settings').doc('general').get(),
            ]);

            const school = schoolSnap.data() ?? {};
            const s = settingsSnap.data() ?? {};

            res.status(200).json({
                success: true,
                settings: {
                    schoolName: school.name ?? '',
                    schoolCode: school.schoolCode ?? '',
                    principalName: school.principalName ?? '',
                    phone: school.phone ?? '',
                    address: school.address ?? '',
                    website: school.website ?? '',
                    academicYear: s.academicYear ?? '2026-2027',
                    schoolTiming: s.schoolTiming ?? '08:00 AM - 02:00 PM',
                    attendanceMode: s.attendanceMode ?? 'Daily',
                    currencySymbol: s.currencySymbol ?? '₹',
                    receiptPrefix: s.receiptPrefix ?? 'RCPT-',
                },
            });
        } catch (error) {
            console.error('Fetch school settings error:', error);
            sendError(res, 'Unable to load school settings', 500);
        }
    }
);

// PUT /api/school-settings
router.put(
    '/settings',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolAdminContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = schoolSettingsSchema.safeParse(req.body);
            if (!parsed.success) {
                res.status(400).json({
                    success: false,
                    message:
                        parsed.error.issues[0]?.message ||
                        'Invalid school settings',
                    errors: parsed.error.flatten(),
                });
                return;
            }

            const data = parsed.data;
            const schoolRef = db.collection('schools').doc(schoolId);
            const now = Timestamp.now();

            const schoolPatch: Record<string, unknown> = { updatedAt: now };
            if (data.principalName !== undefined) {
                schoolPatch.principalName = data.principalName;
            }
            if (data.phone !== undefined) schoolPatch.phone = data.phone;
            if (data.address !== undefined) schoolPatch.address = data.address;
            if (data.website !== undefined) schoolPatch.website = data.website;

            await Promise.all([
                schoolRef.update(schoolPatch),
                schoolRef.collection('settings').doc('general').set(
                    {
                        academicYear: data.academicYear,
                        schoolTiming: data.schoolTiming,
                        attendanceMode: data.attendanceMode,
                        currencySymbol: data.currencySymbol,
                        receiptPrefix: data.receiptPrefix,
                        updatedAt: now,
                    },
                    { merge: true }
                ),
            ]);

            res.status(200).json({
                success: true,
                message: 'School settings updated successfully!',
            });
        } catch (error) {
            console.error('Update school settings error:', error);
            sendError(res, 'Unable to save school settings', 500);
        }
    }
);

export default router;
