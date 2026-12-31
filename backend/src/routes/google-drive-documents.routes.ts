
import { Router, type Response } from 'express';
import multer from 'multer';
import { Readable } from 'stream';
import { Timestamp } from 'firebase-admin/firestore';

import { db } from '../config/firebase.js';

import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';

import { getGoogleDriveClient } from '../config/google-drive.js';
import { decryptGoogleToken } from '../utils/google-token-encryption.js';
import { requireActiveSubscriptionGuard } from '../utils/subscription-enforcement.js';

const router = Router();

const upload = multer({
    storage: multer.memoryStorage(),
    limits: {
        fileSize: 20 * 1024 * 1024,
    },
});

const allowedMimeTypes = [
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'text/plain',
    'text/csv',
];

const getVerifiedSchoolId = async (
    uid: string
): Promise<string | null> => {
    const userSnapshot = await db.collection('users').doc(uid).get();

    if (!userSnapshot.exists) return null;

    const userData = userSnapshot.data();

    if (
        userData?.role !== 'school_admin' ||
        typeof userData.schoolId !== 'string'
    ) {
        return null;
    }

    const schoolId = userData.schoolId;

    const schoolSnapshot = await db
        .collection('schools')
        .doc(schoolId)
        .get();

    if (
        !schoolSnapshot.exists ||
        schoolSnapshot.data()?.adminUid !== uid
    ) {
        return null;
    }

    return schoolId;
};

const getDriveForSchool = async (schoolId: string) => {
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

    let documentsFolderId =
        integration.documentsFolderId as string | undefined;

    if (!documentsFolderId) {
        const folder = await drive.files.create({
            requestBody: {
                name: 'Documents',
                mimeType: 'application/vnd.google-apps.folder',
                parents: [rootFolderId],
            },
            fields: 'id',
        });

        if (!folder.data.id) {
            throw new Error('Unable to create Documents folder');
        }

        documentsFolderId = folder.data.id;
    }

    await integrationRef.set(
        {
            rootFolderId,
            documentsFolderId,
            updatedAt: Timestamp.now(),
        },
        { merge: true }
    );

    return {
        drive,
        documentsFolderId,
    };
};

// Upload a school document
router.post(
    '/',
    verifyFirebaseToken,
    requireRole('school_admin'),
    requireActiveSubscriptionGuard,
    upload.single('file'),
    async (req, res) => {
        try {
            const authenticatedReq = req as AuthenticatedRequest;
            const uid = authenticatedReq.user?.uid;

            if (!uid) {
                res.status(401).json({
                    success: false,
                    message: 'Authentication required',
                });
                return;
            }

            const schoolId = await getVerifiedSchoolId(uid);

            if (!schoolId) {
                res.status(403).json({
                    success: false,
                    message: 'School ownership verification failed',
                });
                return;
            }

            const file = req.file;

            if (!file) {
                res.status(400).json({
                    success: false,
                    message: 'Please select a document',
                });
                return;
            }

            if (!allowedMimeTypes.includes(file.mimetype)) {
                res.status(415).json({
                    success: false,
                    message: 'This document file type is not allowed',
                });
                return;
            }

            const { drive, documentsFolderId } =
                await getDriveForSchool(schoolId);

            const safeName = file.originalname
                .replace(/[\\/:*?"<>|]/g, '_')
                .slice(0, 150);

            const uploadedFile = await drive.files.create({
                requestBody: {
                    name: safeName,
                    mimeType: file.mimetype,
                    parents: [documentsFolderId],
                },
                media: {
                    mimeType: file.mimetype,
                    body: Readable.from(file.buffer),
                },
                fields: 'id,name,mimeType,size,webViewLink',
            });

            const fileData = uploadedFile.data;

            if (!fileData.id) {
                throw new Error('Google Drive did not return a file ID');
            }

            await db
                .collection('schools')
                .doc(schoolId)
                .collection('documents')
                .doc(fileData.id)
                .set({
                    fileId: fileData.id,
                    name: fileData.name || safeName,
                    mimeType: fileData.mimeType || file.mimetype,
                    size: fileData.size || String(file.size),
                    webViewLink: fileData.webViewLink || null,
                    uploadedBy: uid,
                    uploadedAt: Timestamp.now(),
                });

            res.status(201).json({
                success: true,
                message: 'Document uploaded successfully',
                document: {
                    fileId: fileData.id,
                    name: fileData.name || safeName,
                    mimeType: fileData.mimeType || file.mimetype,
                    size: fileData.size || String(file.size),
                },
            });
        } catch (error) {
            console.error('Document upload error:', error);

            res.status(500).json({
                success: false,
                message:
                    error instanceof Error
                        ? error.message
                        : 'Unable to upload document',
            });
        }
    }
);

// List school documents
router.get(
    '/',
    verifyFirebaseToken,
    requireRole('school_admin'),
    requireActiveSubscriptionGuard,
    async (req, res) => {
        try {
            const authenticatedReq = req as AuthenticatedRequest;
            const uid = authenticatedReq.user?.uid;

            if (!uid) {
                res.status(401).json({
                    success: false,
                    message: 'Authentication required',
                });
                return;
            }

            const schoolId = await getVerifiedSchoolId(uid);

            if (!schoolId) {
                res.status(403).json({
                    success: false,
                    message: 'School ownership verification failed',
                });
                return;
            }

            const snapshot = await db
                .collection('schools')
                .doc(schoolId)
                .collection('documents')
                .orderBy('uploadedAt', 'desc')
                .get();

            const documents = snapshot.docs.map((doc) => {
                const data = doc.data();

                return {
                    fileId: data.fileId,
                    name: data.name,
                    mimeType: data.mimeType,
                    size: data.size,
                    uploadedAt: data.uploadedAt?.toDate?.() ?? null,
                };
            });

            res.json({
                success: true,
                documents,
            });
        } catch (error) {
            console.error('Document list error:', error);

            res.status(500).json({
                success: false,
                message: 'Unable to load documents',
            });
        }
    }
);

// Download a school document
router.get(
    '/:documentId/download',
    verifyFirebaseToken,
    requireRole('school_admin'),
    requireActiveSubscriptionGuard,
    async (req, res) => {
        try {
            const authenticatedReq = req as AuthenticatedRequest;
            const uid = authenticatedReq.user?.uid;

            if (!uid) {
                res.status(401).json({
                    success: false,
                    message: 'Authentication required',
                });
                return;
            }

            const schoolId = await getVerifiedSchoolId(uid);

            if (!schoolId) {
                res.status(403).json({
                    success: false,
                    message: 'School ownership verification failed',
                });
                return;
            }

            const documentIdParam = req.params.documentId;
            const documentId = Array.isArray(documentIdParam)
                ? documentIdParam[0]
                : documentIdParam;

            const documentRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('documents')
                .doc(documentId);

            const documentSnapshot = await documentRef.get();

            if (!documentSnapshot.exists) {
                res.status(404).json({
                    success: false,
                    message: 'Document not found',
                });
                return;
            }

            const document = documentSnapshot.data();

            if (!document?.fileId) {
                res.status(404).json({
                    success: false,
                    message: 'Document file information is missing',
                });
                return;
            }

            const { drive } = await getDriveForSchool(schoolId);

            const fileResponse = await drive.files.get(
                {
                    fileId: document.fileId,
                    alt: 'media',
                },
                {
                    responseType: 'stream',
                }
            );

            res.setHeader(
                'Content-Type',
                document.mimeType || 'application/octet-stream'
            );

            res.setHeader(
                'Content-Disposition',
                `attachment; filename*=UTF-8''${encodeURIComponent(
                    document.name || 'document'
                )}`
            );

            res.setHeader('X-Content-Type-Options', 'nosniff');

            (fileResponse.data as Readable).on('error', (error) => {
                console.error('Document download stream error:', error);

                if (!res.headersSent) {
                    res.status(500).end();
                } else {
                    res.destroy(error);
                }
            });

            (fileResponse.data as Readable).pipe(res);
        } catch (error) {
            console.error('Document download error:', error);

            if (!res.headersSent) {
                res.status(500).json({
                    success: false,
                    message: 'Unable to download document',
                });
            }
        }
    }
);

// Delete a school document
router.delete(
    '/:documentId',
    verifyFirebaseToken,
    requireRole('school_admin'),
    requireActiveSubscriptionGuard,
    async (req, res) => {
        try {
            const authenticatedReq = req as AuthenticatedRequest;
            const uid = authenticatedReq.user?.uid;

            if (!uid) {
                res.status(401).json({
                    success: false,
                    message: 'Authentication required',
                });
                return;
            }

            const schoolId = await getVerifiedSchoolId(uid);

            if (!schoolId) {
                res.status(403).json({
                    success: false,
                    message: 'School ownership verification failed',
                });
                return;
            }

            const documentIdParam = req.params.documentId;
            const documentId = Array.isArray(documentIdParam)
                ? documentIdParam[0]
                : documentIdParam;

            const documentRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('documents')
                .doc(documentId);

            const documentSnapshot = await documentRef.get();

            if (!documentSnapshot.exists) {
                res.status(404).json({
                    success: false,
                    message: 'Document not found',
                });
                return;
            }

            const document = documentSnapshot.data();

            if (!document?.fileId) {
                res.status(404).json({
                    success: false,
                    message: 'Document file information is missing',
                });
                return;
            }

            const { drive } = await getDriveForSchool(schoolId);

            await drive.files.delete({
                fileId: document.fileId,
            });

            await documentRef.delete();

            res.json({
                success: true,
                message: 'Document deleted successfully',
            });
        } catch (error) {
            console.error('Document delete error:', error);

            res.status(500).json({
                success: false,
                message: 'Unable to delete document',
            });
        }
    }
);

export default router;
