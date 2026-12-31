import type { Response } from 'express';
import { Timestamp } from 'firebase-admin/firestore';
import type { drive_v3 } from 'googleapis';

import { db } from '../config/firebase.js';
import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';
import { getGoogleDriveClient } from '../config/google-drive.js';
import { decryptGoogleToken } from './google-token-encryption.js';
import { enforceSchoolSubscriptionForRequest } from './subscription-enforcement.js';

export type SchoolDocumentCategory = 'Documents' | 'Students';

export async function resolveSchoolAdminContext(
    req: AuthenticatedRequest,
    res: Response
): Promise<string | null> {
    const uid = req.user?.uid;
    if (!uid) {
        res.status(401).json({
            success: false,
            message: 'Authentication required',
        });
        return null;
    }

    const schoolId = await getVerifiedSchoolId(uid);
    if (!schoolId) {
        res.status(403).json({
            success: false,
            message: 'School ownership verification failed',
        });
        return null;
    }

    const allowed = await enforceSchoolSubscriptionForRequest(schoolId, req, res);
    if (!allowed) {
        return null;
    }

    return schoolId;
}

/**
 * Resolves the verified schoolId owned by the authenticated school_admin UID.
 */
export async function getVerifiedSchoolId(
    uid: string
): Promise<string | null> {
    const userSnapshot = await db.collection('users').doc(uid).get();

    if (!userSnapshot.exists) {
        return null;
    }

    const userData = userSnapshot.data();
    if (
        userData?.role !== 'school_admin' ||
        typeof userData.schoolId !== 'string' ||
        !userData.schoolId
    ) {
        return null;
    }

    const schoolId = userData.schoolId;
    const schoolSnapshot = await db.collection('schools').doc(schoolId).get();

    if (!schoolSnapshot.exists || schoolSnapshot.data()?.adminUid !== uid) {
        return null;
    }

    return schoolId;
}

/**
 * Connects to a school's Google Drive and ensures its category subfolder exists.
 */
export async function getSchoolDriveSubfolder(
    schoolId: string,
    category: SchoolDocumentCategory
): Promise<{ drive: drive_v3.Drive; folderId: string }> {
    const integrationRef = db
        .collection('schools')
        .doc(schoolId)
        .collection('integrations')
        .doc('googleDrive');

    const snapshot = await integrationRef.get();
    if (!snapshot.exists) {
        throw new Error('Google Drive is not connected');
    }

    const integration = snapshot.data();
    if (
        integration?.status !== 'connected' ||
        !integration.refreshTokenEncrypted ||
        !integration.refreshTokenIv ||
        !integration.refreshTokenAuthTag
    ) {
        throw new Error('Google Drive connection is incomplete');
    }

    const refreshToken = decryptGoogleToken({
        encrypted: integration.refreshTokenEncrypted,
        iv: integration.refreshTokenIv,
        authTag: integration.refreshTokenAuthTag,
    });

    const drive = getGoogleDriveClient(refreshToken);
    let rootFolderId = integration.rootFolderId as string | undefined;

    if (!rootFolderId) {
        const rootFolder = await drive.files.create({
            requestBody: {
                name: `RamyaEdu - ${schoolId}`,
                mimeType: 'application/vnd.google-apps.folder',
            },
            fields: 'id',
        });

        if (!rootFolder.data.id) {
            throw new Error('Unable to create school Drive folder');
        }
        rootFolderId = rootFolder.data.id;
    }

    const fieldName =
        category === 'Documents' ? 'documentsFolderId' : 'studentsFolderId';
    let folderId = integration[fieldName] as string | undefined;

    if (!folderId) {
        const folder = await drive.files.create({
            requestBody: {
                name: category,
                mimeType: 'application/vnd.google-apps.folder',
                parents: [rootFolderId],
            },
            fields: 'id',
        });

        if (!folder.data.id) {
            throw new Error(`Unable to create ${category} folder`);
        }
        folderId = folder.data.id;
    }

    await integrationRef.set(
        {
            rootFolderId,
            [fieldName]: folderId,
            updatedAt: Timestamp.now(),
        },
        { merge: true }
    );

    return { drive, folderId };
}

export interface TeacherContext {
    uid: string;
    schoolId: string;
    staffId: string;
    name: string;
    email: string;
    employeeId: string;
    subjectOrDepartment: string;
    roleCategory?: string;
    phone?: string;
}

/**
 * Resolves a verified active staff member context (teacher or non_teaching_staff) for an active school.
 */
async function resolveStaffMemberContext(
    req: AuthenticatedRequest,
    res: Response,
    expectedRole: 'teacher' | 'non_teaching_staff',
    roleLabel: string
): Promise<TeacherContext | null> {
    const uid = req.user?.uid;
    if (!uid) {
        res.status(401).json({
            success: false,
            message: 'Authentication required',
        });
        return null;
    }

    const userSnap = await db.collection('users').doc(uid).get();
    if (!userSnap.exists) {
        res.status(403).json({
            success: false,
            message: `${roleLabel} profile not found`,
        });
        return null;
    }

    const u = userSnap.data() ?? {};
    const schoolId = typeof u.schoolId === 'string' ? u.schoolId : '';
    if (u.role !== expectedRole || !schoolId) {
        res.status(403).json({
            success: false,
            message: `${roleLabel} school access could not be verified`,
        });
        return null;
    }

    if (String(u.status ?? 'active').toLowerCase() !== 'active') {
        res.status(403).json({
            success: false,
            message: `${roleLabel} account is inactive. Contact School Admin.`,
        });
        return null;
    }

    const schoolSnap = await db.collection('schools').doc(schoolId).get();
    if (
        !schoolSnap.exists ||
        String(schoolSnap.data()?.status ?? 'active').toLowerCase() !== 'active'
    ) {
        res.status(403).json({
            success: false,
            message: 'School account is inactive or unavailable',
        });
        return null;
    }

    if (!(await enforceSchoolSubscriptionForRequest(schoolId, req, res))) {
        return null;
    }

    const staffId = typeof u.staffId === 'string' ? u.staffId : '';
    let employeeId = String(u.employeeId ?? '');
    let subjectOrDepartment = String(u.subjectOrDepartment ?? '');
    let name = String(u.name ?? '');
    let roleCategory = expectedRole === 'teacher' ? 'Teacher' : 'Non-Teaching Staff';
    let phone = String(u.phone ?? '');

    if (staffId) {
        const staffSnap = await db
            .collection('schools')
            .doc(schoolId)
            .collection('staff')
            .doc(staffId)
            .get();
        if (staffSnap.exists) {
            const sd = staffSnap.data() ?? {};
            if (String(sd.status ?? 'Active') !== 'Active') {
                res.status(403).json({
                    success: false,
                    message: 'Your staff profile is currently inactive.',
                });
                return null;
            }
            name = String(sd.name ?? name);
            employeeId = String(sd.employeeId ?? employeeId);
            subjectOrDepartment = String(
                sd.subjectOrDepartment ?? subjectOrDepartment
            );
            roleCategory = String(sd.roleCategory ?? roleCategory);
            phone = String(sd.phone ?? phone);
        }
    }

    return {
        uid,
        schoolId,
        staffId,
        name,
        email: String(u.email ?? req.user?.email ?? ''),
        employeeId,
        subjectOrDepartment,
        roleCategory,
        phone,
    };
}

/**
 * Resolves the verified teacher context and active school ownership for a logged-in teacher UID.
 */
export async function resolveTeacherContext(
    req: AuthenticatedRequest,
    res: Response
): Promise<TeacherContext | null> {
    return resolveStaffMemberContext(req, res, 'teacher', 'Teacher');
}

/**
 * Resolves the verified non-teaching staff context and active school ownership for a logged-in staff UID.
 */
export async function resolveNonTeachingStaffContext(
    req: AuthenticatedRequest,
    res: Response
): Promise<TeacherContext | null> {
    return resolveStaffMemberContext(
        req,
        res,
        'non_teaching_staff',
        'Staff'
    );
}

export interface StudentContext {
    uid: string;
    schoolId: string;
    studentId: string;
    name: string;
    email: string;
    admissionNo: string;
    className: string;
    section: string;
}

/**
 * Resolves the verified student context and active school ownership for a logged-in student UID.
 */
export async function resolveStudentContext(
    req: AuthenticatedRequest,
    res: Response
): Promise<StudentContext | null> {
    const uid = req.user?.uid;
    if (!uid) {
        res.status(401).json({
            success: false,
            message: 'Authentication required',
        });
        return null;
    }

    const userSnap = await db.collection('users').doc(uid).get();
    if (!userSnap.exists) {
        res.status(403).json({
            success: false,
            message: 'Student profile not found',
        });
        return null;
    }

    const u = userSnap.data() ?? {};
    const schoolId = typeof u.schoolId === 'string' ? u.schoolId : '';
    const studentId = typeof u.studentId === 'string' ? u.studentId : '';
    if (u.role !== 'student' || !schoolId || !studentId) {
        res.status(403).json({
            success: false,
            message: 'Student school access could not be verified',
        });
        return null;
    }

    if (String(u.status ?? 'active').toLowerCase() !== 'active') {
        res.status(403).json({
            success: false,
            message: 'Student account is inactive. Contact School Admin.',
        });
        return null;
    }

    const schoolSnap = await db.collection('schools').doc(schoolId).get();
    if (
        !schoolSnap.exists ||
        String(schoolSnap.data()?.status ?? 'active').toLowerCase() !== 'active'
    ) {
        res.status(403).json({
            success: false,
            message: 'School account is inactive or unavailable',
        });
        return null;
    }

    if (!(await enforceSchoolSubscriptionForRequest(schoolId, req, res))) {
        return null;
    }

    const stuSnap = await db
        .collection('schools')
        .doc(schoolId)
        .collection('students')
        .doc(studentId)
        .get();

    if (!stuSnap.exists) {
        res.status(404).json({
            success: false,
            message: 'Linked student record not found',
        });
        return null;
    }

    const sd = stuSnap.data() ?? {};
    if (String(sd.status ?? 'Active') !== 'Active') {
        res.status(403).json({
            success: false,
            message: 'Student enrollment status is currently inactive.',
        });
        return null;
    }

    return {
        uid,
        schoolId,
        studentId,
        name: String(sd.name ?? u.name ?? ''),
        email: String(u.email ?? req.user?.email ?? ''),
        admissionNo: String(sd.admissionNo ?? u.admissionNo ?? ''),
        className: String(sd.className ?? u.className ?? ''),
        section: String(sd.section ?? u.section ?? ''),
    };
}

export interface ParentChildSummary {
    studentId: string;
    name: string;
    admissionNo: string;
    className: string;
    section: string;
}

export interface ParentContext {
    uid: string;
    schoolId: string;
    name: string;
    email: string;
    children: ParentChildSummary[];
}

/**
 * Resolves the verified parent context and linked student records inside an active school.
 */
export async function resolveParentContext(
    req: AuthenticatedRequest,
    res: Response
): Promise<ParentContext | null> {
    const uid = req.user?.uid;
    if (!uid) {
        res.status(401).json({
            success: false,
            message: 'Authentication required',
        });
        return null;
    }

    const userSnap = await db.collection('users').doc(uid).get();
    if (!userSnap.exists) {
        res.status(403).json({
            success: false,
            message: 'Parent profile not found',
        });
        return null;
    }

    const u = userSnap.data() ?? {};
    const schoolId = typeof u.schoolId === 'string' ? u.schoolId : '';
    const rawStudentIds: string[] = Array.isArray(u.studentIds)
        ? u.studentIds.map((e: unknown) => String(e ?? '').trim()).filter(Boolean)
        : typeof u.studentId === 'string' && u.studentId
          ? [u.studentId]
          : [];

    if (u.role !== 'parent' || !schoolId || rawStudentIds.length === 0) {
        res.status(403).json({
            success: false,
            message: 'Parent student linkage could not be verified',
        });
        return null;
    }

    if (String(u.status ?? 'active').toLowerCase() !== 'active') {
        res.status(403).json({
            success: false,
            message: 'Parent account is inactive. Contact School Admin.',
        });
        return null;
    }

    const schoolSnap = await db.collection('schools').doc(schoolId).get();
    if (
        !schoolSnap.exists ||
        String(schoolSnap.data()?.status ?? 'active').toLowerCase() !== 'active'
    ) {
        res.status(403).json({
            success: false,
            message: 'School account is inactive or unavailable',
        });
        return null;
    }

    if (!(await enforceSchoolSubscriptionForRequest(schoolId, req, res))) {
        return null;
    }

    const studentsRef = db
        .collection('schools')
        .doc(schoolId)
        .collection('students');
    const childSnaps = await Promise.all(
        rawStudentIds.map((sid) => studentsRef.doc(sid).get())
    );

    const children: ParentChildSummary[] = [];
    for (const snap of childSnaps) {
        if (!snap.exists) continue;
        const sd = snap.data() ?? {};
        children.push({
            studentId: snap.id,
            name: String(sd.name ?? ''),
            admissionNo: String(sd.admissionNo ?? ''),
            className: String(sd.className ?? ''),
            section: String(sd.section ?? ''),
        });
    }

    if (children.length === 0) {
        res.status(404).json({
            success: false,
            message: 'No linked student record found',
        });
        return null;
    }

    return {
        uid,
        schoolId,
        name: String(u.name ?? 'Parent'),
        email: String(u.email ?? req.user?.email ?? ''),
        children,
    };
}
