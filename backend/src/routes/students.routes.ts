import { Router, type Response } from 'express';
import multer from 'multer';
import { Readable } from 'stream';
import { Timestamp, FieldValue } from 'firebase-admin/firestore';
import { z } from 'zod';

import { auth, db } from '../config/firebase.js';
import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';
import {
    getSchoolDriveSubfolder,
    getVerifiedSchoolId,
} from '../utils/school-access.js';
import { enforceSchoolSubscriptionForRequest } from '../utils/subscription-enforcement.js';

const router = Router();

export const studentPayloadSchema = z.object({
    name: z.string().trim().min(2, 'Student name is required').max(120),
    admissionNo: z
        .string()
        .trim()
        .min(1, 'Admission number is required')
        .max(60),
    className: z.string().trim().min(1, 'Class is required').max(40),
    section: z.string().trim().min(1, 'Section is required').max(20),
    phone: z.string().trim().min(7, 'Phone is required').max(20),
    status: z.enum(['Active', 'Inactive']).default('Active'),
    dob: z.string().trim().max(40).optional().default(''),
    gender: z.string().trim().max(24).optional().default(''),
    fatherName: z.string().trim().max(120).optional().default(''),
    motherName: z.string().trim().max(120).optional().default(''),
    email: z
        .string()
        .trim()
        .email('Invalid email address')
        .optional()
        .or(z.literal(''))
        .default(''),
    address: z.string().trim().max(300).optional().default(''),
    city: z.string().trim().max(80).optional().default(''),
    pinCode: z.string().trim().max(20).optional().default(''),
});

export type StudentDocType = 'photo' | 'birth_certificate';

const upload = multer({
    storage: multer.memoryStorage(),
    limits: {
        fileSize: 10 * 1024 * 1024,
    },
});

const PHOTO_MIME_TYPES = new Set(['image/jpeg', 'image/png', 'image/webp']);
const CERTIFICATE_MIME_TYPES = new Set([
    'application/pdf',
    'image/jpeg',
    'image/png',
]);

export const provisionStudentLoginSchema = z.object({
    email: z.string().trim().email('Valid email is required'),
    password: z
        .string()
        .min(8, 'Temporary password must be at least 8 characters'),
});

export const provisionParentLoginSchema = z.object({
    parentName: z.string().trim().max(120).optional().default(''),
    email: z.string().trim().email('Valid parent email is required'),
    password: z
        .string()
        .min(8, 'Temporary password must be at least 8 characters'),
});

export function normalizeAdmissionNo(value: string): string {
    return value.trim().toLowerCase();
}

function sendError(res: Response, message: string, status = 400): void {
    res.status(status).json({
        success: false,
        message,
    });
}

function serializeStudent(
    id: string,
    data: FirebaseFirestore.DocumentData
): Record<string, unknown> {
    return {
        id,
        name: data.name ?? '',
        admissionNo: data.admissionNo ?? '',
        className: data.className ?? '',
        section: data.section ?? '',
        phone: data.phone ?? '',
        status: data.status ?? 'Active',
        dob: data.dob ?? '',
        gender: data.gender ?? '',
        fatherName: data.fatherName ?? '',
        motherName: data.motherName ?? '',
        email: data.email ?? '',
        address: data.address ?? '',
        city: data.city ?? '',
        pinCode: data.pinCode ?? '',
        photoFileId: data.photoFileId ?? '',
        photoMimeType: data.photoMimeType ?? '',
        birthCertificateFileId: data.birthCertificateFileId ?? '',
        birthCertificateName: data.birthCertificateName ?? '',
        birthCertificateExtension: data.birthCertificateExtension ?? '',
        birthCertificateMimeType: data.birthCertificateMimeType ?? '',
        hasLogin: Boolean(data.hasLogin || data.authUid),
        authUid: data.authUid ?? '',
        hasParentLogin: Boolean(data.hasParentLogin || data.parentAuthUid),
        parentAuthUid: data.parentAuthUid ?? '',
        parentLoginEmail: data.parentLoginEmail ?? '',
        createdAt: data.createdAt?.toDate?.()?.toISOString?.() ?? null,
        updatedAt: data.updatedAt?.toDate?.()?.toISOString?.() ?? null,
    };
}

function singleParam(raw: string | string[] | undefined): string {
    return Array.isArray(raw) ? raw[0] ?? '' : raw ?? '';
}

async function resolveSchoolContext(
    req: AuthenticatedRequest,
    res: Response
): Promise<string | null> {
    const uid = req.user?.uid;
    if (!uid) {
        sendError(res, 'Authentication required', 401);
        return null;
    }

    const schoolId = await getVerifiedSchoolId(uid);
    if (!schoolId) {
        sendError(res, 'School ownership verification failed', 403);
        return null;
    }

    if (!(await enforceSchoolSubscriptionForRequest(schoolId, req, res))) {
        return null;
    }

    return schoolId;
}

// GET /api/students - List school students isolated by schoolId
router.get(
    '/',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const snapshot = await db
                .collection('schools')
                .doc(schoolId)
                .collection('students')
                .orderBy('createdAt', 'desc')
                .get();

            const search = String(req.query.search ?? '')
                .trim()
                .toLowerCase();
            const statusFilter = String(req.query.status ?? '')
                .trim()
                .toLowerCase();

            const students = snapshot.docs
                .map((doc) => serializeStudent(doc.id, doc.data()))
                .filter((student) => {
                    const statusOk =
                        !statusFilter ||
                        statusFilter === 'all' ||
                        String(student.status).toLowerCase() === statusFilter;
                    if (!statusOk) return false;

                    if (!search) return true;
                    return [
                        student.name,
                        student.admissionNo,
                        student.fatherName,
                        student.phone,
                        student.className,
                        student.section,
                    ].some((field) =>
                        String(field ?? '').toLowerCase().includes(search)
                    );
                });

            res.status(200).json({
                success: true,
                students,
            });
        } catch (error) {
            console.error('List students error:', error);
            sendError(res, 'Unable to load students', 500);
        }
    }
);

// POST /api/students - Create student inside verified school
router.post(
    '/',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const parsed = studentPayloadSchema.safeParse(req.body);
            if (!parsed.success) {
                res.status(400).json({
                    success: false,
                    message:
                        parsed.error.issues[0]?.message ||
                        'Invalid student details',
                    errors: parsed.error.flatten(),
                });
                return;
            }

            const data = parsed.data;
            const admissionNoLower = normalizeAdmissionNo(data.admissionNo);
            const studentsRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('students');

            const duplicate = await studentsRef
                .where('admissionNoLower', '==', admissionNoLower)
                .limit(1)
                .get();

            if (!duplicate.empty) {
                sendError(
                    res,
                    'This Admission Number is already registered.',
                    409
                );
                return;
            }

            const now = Timestamp.now();
            const docRef = studentsRef.doc();
            const payload = {
                ...data,
                schoolId,
                admissionNoLower,
                photoFileId: '',
                photoMimeType: '',
                birthCertificateFileId: '',
                birthCertificateName: '',
                birthCertificateExtension: '',
                birthCertificateMimeType: '',
                createdAt: now,
                updatedAt: now,
            };

            await docRef.set(payload);

            res.status(201).json({
                success: true,
                message: 'Student added successfully!',
                student: serializeStudent(docRef.id, payload),
            });
        } catch (error) {
            console.error('Create student error:', error);
            sendError(res, 'Unable to add student', 500);
        }
    }
);

// POST /api/students/:studentId/provision-login - Create portal credentials for a student
router.post(
    '/:studentId/provision-login',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        let createdUid = '';
        try {
            const schoolId = await resolveSchoolContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const studentId = singleParam(req.params.studentId);
            if (!studentId) {
                sendError(res, 'Student ID is required');
                return;
            }
            const parsed = provisionStudentLoginSchema.safeParse(req.body);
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
                .collection('students')
                .doc(studentId);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Student not found', 404);
                return;
            }

            const existing = snap.data() ?? {};
            if (existing.hasLogin && existing.authUid) {
                sendError(
                    res,
                    'Student portal login is already active',
                    409
                );
                return;
            }

            try {
                const userRec = await auth.createUser({
                    email: parsed.data.email,
                    password: parsed.data.password,
                    displayName: String(existing.name ?? 'Student'),
                    disabled: String(existing.status ?? 'Active') !== 'Active',
                });
                createdUid = userRec.uid;
                await auth.setCustomUserClaims(createdUid, { role: 'student' });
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
                .doc(createdUid)
                .set({
                    uid: createdUid,
                    name: String(existing.name ?? ''),
                    email: parsed.data.email,
                    phone: String(existing.phone ?? ''),
                    role: 'student',
                    schoolId,
                    studentId,
                    admissionNo: String(existing.admissionNo ?? ''),
                    className: String(existing.className ?? ''),
                    section: String(existing.section ?? ''),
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
                authUid: createdUid,
                updatedAt: Timestamp.now(),
            });

            createdUid = '';
            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                student: serializeStudent(studentId, refreshed.data() ?? {}),
            });
        } catch (error) {
            if (createdUid) {
                try {
                    await auth.deleteUser(createdUid);
                } catch (_) {
                    // Best-effort cleanup
                }
            }
            console.error('Provision student login error:', error);
            sendError(res, 'Unable to create student portal login', 500);
        }
    }
);

// POST /api/students/:studentId/provision-parent-login - Create or link parent portal login
router.post(
    '/:studentId/provision-parent-login',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        let createdUid = '';
        try {
            const schoolId = await resolveSchoolContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const studentId = singleParam(req.params.studentId);
            if (!studentId) {
                sendError(res, 'Student ID is required');
                return;
            }
            const parsed = provisionParentLoginSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message ||
                        'Valid parent email and 8+ character password required'
                );
                return;
            }

            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('students')
                .doc(studentId);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Student not found', 404);
                return;
            }

            const existing = snap.data() ?? {};
            const displayParentName =
                parsed.data.parentName ||
                String(existing.fatherName ?? '').trim() ||
                String(existing.motherName ?? '').trim() ||
                `${String(existing.name ?? 'Student')} Parent`;

            let parentUid = '';
            let linkedExisting = false;
            try {
                const existingAuth = await auth.getUserByEmail(
                    parsed.data.email
                );
                const userDoc = await db
                    .collection('users')
                    .doc(existingAuth.uid)
                    .get();
                const uData = userDoc.data() ?? {};
                if (uData.role !== 'parent' || uData.schoolId !== schoolId) {
                    sendError(
                        res,
                        'Email is already in use by another role or school',
                        409
                    );
                    return;
                }
                parentUid = existingAuth.uid;
                linkedExisting = true;
            } catch (lookupErr: unknown) {
                const code = (lookupErr as { code?: string })?.code;
                if (code !== 'auth/user-not-found') {
                    throw lookupErr;
                }
            }

            if (!linkedExisting) {
                const userRec = await auth.createUser({
                    email: parsed.data.email,
                    password: parsed.data.password,
                    displayName: displayParentName,
                });
                createdUid = userRec.uid;
                parentUid = userRec.uid;
                await auth.setCustomUserClaims(parentUid, { role: 'parent' });
                await db
                    .collection('users')
                    .doc(parentUid)
                    .set({
                        uid: parentUid,
                        name: displayParentName,
                        email: parsed.data.email,
                        phone: String(existing.phone ?? ''),
                        role: 'parent',
                        schoolId,
                        studentIds: [studentId],
                        status: 'active',
                        createdAt: FieldValue.serverTimestamp(),
                        updatedAt: FieldValue.serverTimestamp(),
                    });
            } else {
                await db
                    .collection('users')
                    .doc(parentUid)
                    .update({
                        studentIds: FieldValue.arrayUnion(studentId),
                        updatedAt: FieldValue.serverTimestamp(),
                    });
            }

            await docRef.update({
                hasParentLogin: true,
                parentAuthUid: parentUid,
                parentLoginEmail: parsed.data.email,
                updatedAt: Timestamp.now(),
            });

            createdUid = '';
            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                student: serializeStudent(studentId, refreshed.data() ?? {}),
            });
        } catch (error) {
            if (createdUid) {
                try {
                    await auth.deleteUser(createdUid);
                } catch (_) {
                    // Best-effort cleanup
                }
            }
            console.error('Provision parent login error:', error);
            sendError(res, 'Unable to create parent portal login', 500);
        }
    }
);

// PUT /api/students/:studentId - Update student inside verified school
router.put(
    '/:studentId',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const studentId = singleParam(req.params.studentId);
            if (!studentId) {
                sendError(res, 'Invalid student ID', 400);
                return;
            }

            const parsed = studentPayloadSchema.safeParse(req.body);
            if (!parsed.success) {
                res.status(400).json({
                    success: false,
                    message:
                        parsed.error.issues[0]?.message ||
                        'Invalid student details',
                    errors: parsed.error.flatten(),
                });
                return;
            }

            const studentsRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('students');
            const docRef = studentsRef.doc(studentId);
            const existing = await docRef.get();

            if (!existing.exists) {
                sendError(res, 'Student not found', 404);
                return;
            }

            const data = parsed.data;
            const admissionNoLower = normalizeAdmissionNo(data.admissionNo);
            const duplicate = await studentsRef
                .where('admissionNoLower', '==', admissionNoLower)
                .limit(2)
                .get();

            if (duplicate.docs.some((d) => d.id !== studentId)) {
                sendError(
                    res,
                    'This Admission Number is already registered.',
                    409
                );
                return;
            }

            const updateData = {
                ...data,
                admissionNoLower,
                updatedAt: Timestamp.now(),
            };

            await docRef.update(updateData);
            const updatedSnap = await docRef.get();

            res.status(200).json({
                success: true,
                message: 'Student updated successfully!',
                student: serializeStudent(studentId, updatedSnap.data() ?? {}),
            });
        } catch (error) {
            console.error('Update student error:', error);
            sendError(res, 'Unable to update student', 500);
        }
    }
);

// DELETE /api/students/:studentId - Delete student + cleanup stored Drive files
router.delete(
    '/:studentId',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const studentId = singleParam(req.params.studentId);
            if (!studentId) {
                sendError(res, 'Invalid student ID', 400);
                return;
            }

            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('students')
                .doc(studentId);
            const snap = await docRef.get();

            if (!snap.exists) {
                sendError(res, 'Student not found', 404);
                return;
            }

            const existingData = snap.data() ?? {};
            const fileIds = [
                existingData.photoFileId,
                existingData.birthCertificateFileId,
            ].filter((id): id is string => typeof id === 'string' && id !== '');

            if (fileIds.length > 0) {
                try {
                    const { drive } = await getSchoolDriveSubfolder(
                        schoolId,
                        'Students'
                    );
                    await Promise.allSettled(
                        fileIds.map((fileId) => drive.files.delete({ fileId }))
                    );
                } catch {
                    // Best-effort Drive cleanup if disconnected
                }
            }

            await docRef.delete();

            res.status(200).json({
                success: true,
                message: 'Student deleted successfully!',
            });
        } catch (error) {
            console.error('Delete student error:', error);
            sendError(res, 'Unable to delete student', 500);
        }
    }
);

// POST /api/students/:studentId/documents/:docType - Upload photo or birth certificate to Drive
router.post(
    '/:studentId/documents/:docType',
    verifyFirebaseToken,
    requireRole('school_admin'),
    upload.single('file'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const studentId = singleParam(req.params.studentId);
            const docType = singleParam(req.params.docType) as StudentDocType;
            if (
                !studentId ||
                (docType !== 'photo' && docType !== 'birth_certificate')
            ) {
                sendError(res, 'Invalid student document request', 400);
                return;
            }

            const file = req.file;
            if (!file) {
                sendError(res, 'Please select a file to upload', 400);
                return;
            }

            if (docType === 'photo') {
                if (!PHOTO_MIME_TYPES.has(file.mimetype)) {
                    sendError(res, 'Photo must be JPG, PNG, or WEBP', 400);
                    return;
                }
                if (file.size > 5 * 1024 * 1024) {
                    sendError(res, 'Student photo cannot exceed 5 MB', 400);
                    return;
                }
            } else {
                if (!CERTIFICATE_MIME_TYPES.has(file.mimetype)) {
                    sendError(
                        res,
                        'Birth certificate must be PDF, JPG, or PNG',
                        400
                    );
                    return;
                }
                if (file.size > 10 * 1024 * 1024) {
                    sendError(
                        res,
                        'Birth certificate cannot exceed 10 MB',
                        400
                    );
                    return;
                }
            }

            const docRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('students')
                .doc(studentId);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Student not found', 404);
                return;
            }

            const existing = snap.data() ?? {};
            const { drive, folderId } = await getSchoolDriveSubfolder(
                schoolId,
                'Students'
            );

            const previousFileId =
                docType === 'photo'
                    ? existing.photoFileId
                    : existing.birthCertificateFileId;
            if (typeof previousFileId === 'string' && previousFileId) {
                await drive.files
                    .delete({ fileId: previousFileId })
                    .catch(() => undefined);
            }

            const uploaded = await drive.files.create({
                requestBody: {
                    name: `${studentId}_${docType}_${file.originalname}`,
                    parents: [folderId],
                },
                media: {
                    mimeType: file.mimetype,
                    body: Readable.from(file.buffer),
                },
                fields: 'id,name,mimeType',
            });

            const fileId = uploaded.data.id;
            if (!fileId) {
                sendError(res, 'Failed to store document on Google Drive', 500);
                return;
            }

            const ext =
                file.originalname.split('.').pop()?.toLowerCase() ??
                (file.mimetype === 'application/pdf' ? 'pdf' : 'jpg');

            const patch =
                docType === 'photo'
                    ? {
                          photoFileId: fileId,
                          photoMimeType: file.mimetype,
                          updatedAt: Timestamp.now(),
                      }
                    : {
                          birthCertificateFileId: fileId,
                          birthCertificateName: file.originalname,
                          birthCertificateExtension: ext,
                          birthCertificateMimeType: file.mimetype,
                          updatedAt: Timestamp.now(),
                      };

            await docRef.update(patch);
            const refreshed = await docRef.get();

            res.status(200).json({
                success: true,
                student: serializeStudent(studentId, refreshed.data() ?? {}),
            });
        } catch (error) {
            const msg =
                error instanceof Error ? error.message : 'Document upload failed';
            const status = msg.includes('Google Drive') ? 400 : 500;
            sendError(res, msg, status);
        }
    }
);

// GET /api/students/:studentId/documents/:docType - Stream student photo or certificate
router.get(
    '/:studentId/documents/:docType',
    verifyFirebaseToken,
    requireRole('school_admin'),
    async (req, res) => {
        try {
            const schoolId = await resolveSchoolContext(
                req as AuthenticatedRequest,
                res
            );
            if (!schoolId) return;

            const studentId = singleParam(req.params.studentId);
            const docType = singleParam(req.params.docType) as StudentDocType;
            if (
                !studentId ||
                (docType !== 'photo' && docType !== 'birth_certificate')
            ) {
                sendError(res, 'Invalid student document request', 400);
                return;
            }

            const snap = await db
                .collection('schools')
                .doc(schoolId)
                .collection('students')
                .doc(studentId)
                .get();

            if (!snap.exists) {
                sendError(res, 'Student not found', 404);
                return;
            }

            const data = snap.data() ?? {};
            const fileId =
                docType === 'photo'
                    ? data.photoFileId
                    : data.birthCertificateFileId;
            const mimeType =
                docType === 'photo'
                    ? data.photoMimeType || 'image/jpeg'
                    : data.birthCertificateMimeType || 'application/pdf';

            if (typeof fileId !== 'string' || !fileId) {
                sendError(res, 'Document not uploaded for this student', 404);
                return;
            }

            const { drive } = await getSchoolDriveSubfolder(
                schoolId,
                'Students'
            );
            const driveRes = await drive.files.get(
                { fileId, alt: 'media' },
                { responseType: 'stream' }
            );

            res.setHeader('Content-Type', String(mimeType));
            res.setHeader('Cache-Control', 'private, max-age=300');
            driveRes.data.pipe(res);
        } catch (error) {
            console.error('Stream student document error:', error);
            sendError(res, 'Unable to load student document', 500);
        }
    }
);

export default router;
