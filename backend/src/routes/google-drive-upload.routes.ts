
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
        fileSize: 5 * 1024 * 1024,
    },
});

const allowedMimeTypes = [
    'image/jpeg',
    'image/png',
    'image/webp',
];

type AssetType = 'logo' | 'banner';

// Verify School Admin ownership
const getVerifiedSchoolId = async (
    uid: string
): Promise<string | null> => {
    const userSnapshot = await db
        .collection('users')
        .doc(uid)
        .get();

    if (!userSnapshot.exists) {
        return null;
    }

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

const sendError = (
    res: Response,
    message: string,
    status = 400
) => {
    res.status(status).json({
        success: false,
        message,
    });
};

// Upload School Logo or Banner
router.post(
    '/branding/:assetType',
    verifyFirebaseToken,
    requireRole('school_admin'),
    requireActiveSubscriptionGuard,
    upload.single('file'),
    async (req, res) => {
        try {
            const authenticatedReq = req as AuthenticatedRequest;
            const uid = authenticatedReq.user?.uid;

            if (!uid) {
                sendError(res, 'Authentication required', 401);
                return;
            }

            // Safely read route parameter
            const assetTypeParam = req.params.assetType;

            const assetTypeValue = Array.isArray(assetTypeParam)
                ? assetTypeParam[0]
                : assetTypeParam;

            if (
                assetTypeValue !== 'logo' &&
                assetTypeValue !== 'banner'
            ) {
                sendError(res, 'Invalid asset type');
                return;
            }

            const assetType: AssetType = assetTypeValue;

            // Validate uploaded file
            const file = req.file;

            if (!file) {
                sendError(res, 'Please select an image');
                return;
            }

            if (!allowedMimeTypes.includes(file.mimetype)) {
                sendError(
                    res,
                    'Only JPG, PNG and WEBP images are allowed'
                );
                return;
            }

            // Verify School Admin ownership
            const schoolId = await getVerifiedSchoolId(uid);

            if (!schoolId) {
                sendError(
                    res,
                    'School ownership verification failed',
                    403
                );
                return;
            }

            // Get Google Drive integration
            const integrationRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('integrations')
                .doc('googleDrive');

            const integrationSnapshot = await integrationRef.get();

            if (!integrationSnapshot.exists) {
                sendError(
                    res,
                    'Google Drive is not connected'
                );
                return;
            }

            const integration = integrationSnapshot.data();

            if (
                integration?.status !== 'connected' ||
                !integration.refreshTokenEncrypted ||
                !integration.refreshTokenIv ||
                !integration.refreshTokenAuthTag
            ) {
                sendError(
                    res,
                    'Google Drive connection is incomplete'
                );
                return;
            }

            // Decrypt Google refresh token
            const refreshToken = decryptGoogleToken({
                encrypted: integration.refreshTokenEncrypted,
                iv: integration.refreshTokenIv,
                authTag: integration.refreshTokenAuthTag,
            });

            const drive = getGoogleDriveClient(refreshToken);

            // Create or reuse school's RamyaEdu folder
            let rootFolderId =
                integration.rootFolderId as string | undefined;

            if (!rootFolderId) {
                const rootFolder = await drive.files.create({
                    requestBody: {
                        name: `RamyaEdu - ${schoolId}`,
                        mimeType: 'application/vnd.google-apps.folder',
                    },
                    fields: 'id',
                });

                if (!rootFolder.data.id) {
                    throw new Error(
                        'Unable to create school Drive folder'
                    );
                }

                rootFolderId = rootFolder.data.id;
            }

            // Create or reuse Branding folder
            let brandingFolderId =
                integration.brandingFolderId as string | undefined;

            if (!brandingFolderId) {
                const brandingFolder = await drive.files.create({
                    requestBody: {
                        name: 'Branding',
                        mimeType: 'application/vnd.google-apps.folder',
                        parents: [rootFolderId],
                    },
                    fields: 'id',
                });

                if (!brandingFolder.data.id) {
                    throw new Error(
                        'Unable to create Branding folder'
                    );
                }

                brandingFolderId = brandingFolder.data.id;
            }

            // Save folder IDs in Firestore
            await integrationRef.set(
                {
                    rootFolderId,
                    brandingFolderId,
                    updatedAt: Timestamp.now(),
                },
                { merge: true }
            );

            // Sanitize filename
            const safeName = file.originalname
                .replace(/[\\/:*?"<>|]/g, '_')
                .slice(0, 120);

            // School-specific branding document
            const assetsRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('assets')
                .doc('branding');

            const existingAssets = await assetsRef.get();

            const existingFileId = existingAssets
                .data()?.[assetType]?.fileId as
                string | undefined;

            const media = {
                mimeType: file.mimetype,
                body: Readable.from(file.buffer),
            };

            let uploadedFile;

            // Replace existing logo/banner
            if (existingFileId) {
                uploadedFile = await drive.files.update({
                    fileId: existingFileId,
                    requestBody: {
                        name: `${assetType}-${safeName}`,
                        mimeType: file.mimetype,
                    },
                    media,
                    fields: 'id,name,mimeType,webViewLink,webContentLink',
                });
            } else {
                // Upload new image
                uploadedFile = await drive.files.create({
                    requestBody: {
                        name: `${assetType}-${safeName}`,
                        mimeType: file.mimetype,
                        parents: [brandingFolderId],
                    },
                    media,
                    fields: 'id,name,mimeType,webViewLink,webContentLink',
                });
            }

            const fileData = uploadedFile.data;

            if (!fileData.id) {
                throw new Error(
                    'Google Drive did not return a file ID'
                );
            }

            // Save uploaded asset details in Firestore
            await assetsRef.set(
                {
                    [assetType]: {
                        fileId: fileData.id,
                        name: fileData.name,
                        mimeType: fileData.mimeType,
                        webViewLink: fileData.webViewLink ?? null,
                        webContentLink: fileData.webContentLink ?? null,
                        uploadedAt: Timestamp.now(),
                    },
                    updatedAt: Timestamp.now(),
                },
                { merge: true }
            );

            res.status(200).json({
                success: true,
                message: `School ${assetType} uploaded successfully`,
                asset: {
                    type: assetType,
                    fileId: fileData.id,
                    name: fileData.name,
                    webViewLink: fileData.webViewLink ?? null,
                },
            });

        } catch (error) {
            console.error(
                'Google Drive branding upload error:',
                error
            );

            res.status(500).json({
                success: false,
                message: 'Unable to upload image to Google Drive',
            });
        }
    }
);
// Get uploaded School Logo and Banner
router.get(
    '/branding',
    verifyFirebaseToken,
    requireRole('school_admin'),
    requireActiveSubscriptionGuard,
    async (req, res) => {
        try {
            const authenticatedReq = req as AuthenticatedRequest;
            const uid = authenticatedReq.user?.uid;

            if (!uid) {
                sendError(res, 'Authentication required', 401);
                return;
            }

            const schoolId = await getVerifiedSchoolId(uid);

            if (!schoolId) {
                sendError(res, 'School ownership verification failed', 403);
                return;
            }

            const assetsSnapshot = await db
                .collection('schools')
                .doc(schoolId)
                .collection('assets')
                .doc('branding')
                .get();

            if (!assetsSnapshot.exists) {
                res.json({
                    success: true,
                    assets: {
                        logo: null,
                        banner: null,
                    },
                });
                return;
            }

            const branding = assetsSnapshot.data();

            const integrationSnapshot = await db
                .collection('schools')
                .doc(schoolId)
                .collection('integrations')
                .doc('googleDrive')
                .get();

            if (!integrationSnapshot.exists) {
                sendError(res, 'Google Drive is not connected', 400);
                return;
            }

            const integration = integrationSnapshot.data();

            if (
                integration?.status !== 'connected' ||
                !integration.refreshTokenEncrypted ||
                !integration.refreshTokenIv ||
                !integration.refreshTokenAuthTag
            ) {
                sendError(res, 'Google Drive connection is incomplete', 400);
                return;
            }

            const refreshToken = decryptGoogleToken({
                encrypted: integration.refreshTokenEncrypted,
                iv: integration.refreshTokenIv,
                authTag: integration.refreshTokenAuthTag,
            });

            const drive = getGoogleDriveClient(refreshToken);

            const getAsset = async (assetType: AssetType) => {
                const savedAsset = branding?.[assetType];

                if (!savedAsset?.fileId) {
                    return null;
                }

                const file = await drive.files.get({
                    fileId: savedAsset.fileId,
                    fields: 'id,name,mimeType,webViewLink,thumbnailLink',
                });

                return {
                    type: assetType,
                    fileId: file.data.id,
                    name: file.data.name,
                    mimeType: file.data.mimeType,
                    webViewLink: file.data.webViewLink ?? null,
                    thumbnailLink: file.data.thumbnailLink ?? null,
                    uploadedAt: savedAsset.uploadedAt?.toDate?.() ?? null,
                };
            };

            const [logo, banner] = await Promise.all([
                getAsset('logo'),
                getAsset('banner'),
            ]);

            res.status(200).json({
                success: true,
                assets: {
                    logo,
                    banner,
                },
            });

        } catch (error) {
            console.error('Get branding assets error:', error);

            res.status(500).json({
                success: false,
                message: 'Unable to load school branding assets',
            });
        }
    }
);
export default router;
