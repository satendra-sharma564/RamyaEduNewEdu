
import { Router } from 'express';
import { Readable } from 'stream';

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

type AssetType = 'logo' | 'banner';

const getVerifiedSchoolId = async (
    uid: string
): Promise<string | null> => {
    const userSnapshot = await db.collection('users').doc(uid).get();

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

// Securely stream a private Google Drive image
router.get(
    '/:assetType/:fileId',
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

            const assetTypeParam = req.params.assetType;
            const fileIdParam = req.params.fileId;

            const assetType = Array.isArray(assetTypeParam)
                ? assetTypeParam[0]
                : assetTypeParam;

            const fileId = Array.isArray(fileIdParam)
                ? fileIdParam[0]
                : fileIdParam;

            if (
                assetType !== 'logo' &&
                assetType !== 'banner'
            ) {
                res.status(400).json({
                    success: false,
                    message: 'Invalid asset type',
                });
                return;
            }

            if (!fileId || fileId.length > 200) {
                res.status(400).json({
                    success: false,
                    message: 'Invalid file ID',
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

            // Confirm this file belongs to this school's saved asset.
            const assetSnapshot = await db
                .collection('schools')
                .doc(schoolId)
                .collection('assets')
                .doc('branding')
                .get();

            const savedAsset = assetSnapshot.data()?.[assetType];

            if (!savedAsset || savedAsset.fileId !== fileId) {
                res.status(404).json({
                    success: false,
                    message: 'Image not found',
                });
                return;
            }

            const integrationSnapshot = await db
                .collection('schools')
                .doc(schoolId)
                .collection('integrations')
                .doc('googleDrive')
                .get();

            const integration = integrationSnapshot.data();

            if (
                !integrationSnapshot.exists ||
                integration?.status !== 'connected' ||
                !integration.refreshTokenEncrypted ||
                !integration.refreshTokenIv ||
                !integration.refreshTokenAuthTag
            ) {
                res.status(400).json({
                    success: false,
                    message: 'Google Drive is not connected',
                });
                return;
            }

            const refreshToken = decryptGoogleToken({
                encrypted: integration.refreshTokenEncrypted,
                iv: integration.refreshTokenIv,
                authTag: integration.refreshTokenAuthTag,
            });

            const drive = getGoogleDriveClient(refreshToken);

            const metadata = await drive.files.get({
                fileId,
                fields: 'id,name,mimeType,size',
            });

            const mimeType = metadata.data.mimeType || '';

            if (![
                'image/jpeg',
                'image/png',
                'image/webp',
            ].includes(mimeType)) {
                res.status(415).json({
                    success: false,
                    message: 'Unsupported image type',
                });
                return;
            }

            const imageResponse = await drive.files.get(
                {
                    fileId,
                    alt: 'media',
                },
                {
                    responseType: 'stream',
                }
            );

            res.setHeader('Content-Type', mimeType);
            res.setHeader('Cache-Control', 'private, no-store');
            res.setHeader('X-Content-Type-Options', 'nosniff');

            (imageResponse.data as Readable).pipe(res);

        } catch (error) {
            console.error('Google Drive image preview error:', error);

            if (!res.headersSent) {
                res.status(500).json({
                    success: false,
                    message: 'Unable to load school image',
                });
            } else {
                res.end();
            }
        }
    }
);

export default router;
