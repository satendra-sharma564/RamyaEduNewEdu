
import { Router } from 'express';
import { randomBytes, createHash } from 'crypto';
import { Timestamp } from 'firebase-admin/firestore';
import { google } from 'googleapis';

import { db } from '../config/firebase.js';

import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';

import {
    createGoogleOAuthClient,
    googleOAuthClient,
    GOOGLE_DRIVE_SCOPES,
} from '../config/google-drive.js';

import {
    decryptGoogleToken,
} from '../utils/google-token-encryption.js';
import { requireActiveSubscriptionGuard } from '../utils/subscription-enforcement.js';

const router = Router();

const FRONTEND_URL = (process.env.FRONTEND_URL || 'http://localhost:5173')
    .split(',')
    .map((origin) => origin.trim())
    .find(Boolean) || 'http://localhost:5173';

const STATE_EXPIRY_MINUTES = 10;

const getOAuthClient = () => createGoogleOAuthClient();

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

const redirectToFrontend = (
    res: import('express').Response,
    status: 'connected' | 'error',
    message?: string
) => {
    const url = new URL('/', FRONTEND_URL);

    url.searchParams.set('googleDrive', status);

    if (message) {
        url.searchParams.set('message', message);
    }

    res.redirect(url.toString());
};

// Start Google Drive OAuth
router.get(
    '/connect',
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
                    message: 'School Admin ownership verification failed',
                });
                return;
            }

            const state = randomBytes(32).toString('hex');

            const stateHash = createHash('sha256')
                .update(state)
                .digest('hex');

            const stateRef = db
                .collection('googleDriveOAuthStates')
                .doc(stateHash);

            await stateRef.create({
                uid,
                schoolId,
                expiresAt: Timestamp.fromDate(
                    new Date(
                        Date.now() +
                        STATE_EXPIRY_MINUTES * 60 * 1000
                    )
                ),
                createdAt: Timestamp.now(),
            });

            const authorizationUrl =
                googleOAuthClient.generateAuthUrl({
                    access_type: 'offline',
                    prompt: 'consent',
                    scope: GOOGLE_DRIVE_SCOPES,
                    state,
                    include_granted_scopes: true,
                });

            if (req.accepts('json')) {
                res.status(200).json({
                    success: true,
                    authorizationUrl,
                });
            } else {
                if (req.accepts('json')) {
                    res.status(200).json({
                        success: true,
                        authorizationUrl,
                    });
                } else {
                    res.redirect(authorizationUrl);
                }
            }
        } catch (error) {
            console.error('Google Drive connect error:', error);

            res.status(500).json({
                success: false,
                message: 'Unable to start Google Drive connection',
            });
        }
    }
);

// Google OAuth callback
router.get('/oauth/callback', async (req, res) => {
    try {
        const state = req.query.state;
        const code = req.query.code;
        const oauthError = req.query.error;

        if (oauthError) {
            redirectToFrontend(
                res,
                'error',
                'Google authorization was cancelled'
            );
            return;
        }

        if (
            typeof state !== 'string' ||
            typeof code !== 'string' ||
            !state ||
            !code
        ) {
            redirectToFrontend(res, 'error', 'Invalid OAuth callback');
            return;
        }

        const stateHash = createHash('sha256')
            .update(state)
            .digest('hex');

        const stateRef = db
            .collection('googleDriveOAuthStates')
            .doc(stateHash);

        const stateData = await db.runTransaction(async (transaction) => {
            const snapshot = await transaction.get(stateRef);

            if (!snapshot.exists) {
                return null;
            }

            const data = snapshot.data();

            transaction.delete(stateRef);

            if (
                !data ||
                !data.expiresAt ||
                data.expiresAt.toMillis() < Date.now()
            ) {
                return null;
            }

            return {
                uid: data.uid as string,
                schoolId: data.schoolId as string,
            };
        });

        if (!stateData) {
            redirectToFrontend(
                res,
                'error',
                'OAuth session expired or already used'
            );
            return;
        }

        const { uid, schoolId } = stateData;

        const verifiedSchoolId = await getVerifiedSchoolId(uid);

        if (verifiedSchoolId !== schoolId) {
            redirectToFrontend(
                res,
                'error',
                'School ownership verification failed'
            );
            return;
        }

        const oauthClient = getOAuthClient();

        const { tokens } = await oauthClient.getToken(code);

        if (!tokens.access_token) {
            redirectToFrontend(
                res,
                'error',
                'Google access token was not received'
            );
            return;
        }

        oauthClient.setCredentials(tokens);

        const oauth2 = google.oauth2({
            auth: oauthClient,
            version: 'v2',
        });

        const userInfo = await oauth2.userinfo.get();

        const accountEmail = userInfo.data.email;

        if (!accountEmail) {
            redirectToFrontend(
                res,
                'error',
                'Unable to identify Google account'
            );
            return;
        }

        const integrationRef = db
            .collection('schools')
            .doc(schoolId)
            .collection('integrations')
            .doc('googleDrive');

        const existingIntegration = await integrationRef.get();

        let encryptedTokenData: {
            encrypted: string;
            iv: string;
            authTag: string;
        } | null = null;

        if (tokens.refresh_token) {
            const { encryptGoogleToken } = await import(
                '../utils/google-token-encryption.js'
            );

            encryptedTokenData = encryptGoogleToken(
                tokens.refresh_token
            );
        } else if (existingIntegration.exists) {
            const existingData = existingIntegration.data();

            if (
                existingData?.refreshTokenEncrypted &&
                existingData?.refreshTokenIv &&
                existingData?.refreshTokenAuthTag
            ) {
                encryptedTokenData = {
                    encrypted: existingData.refreshTokenEncrypted,
                    iv: existingData.refreshTokenIv,
                    authTag: existingData.refreshTokenAuthTag,
                };
            }
        }

        if (!encryptedTokenData) {
            redirectToFrontend(
                res,
                'error',
                'Reconnect Google Drive and grant consent again'
            );
            return;
        }

        await integrationRef.set(
            {
                provider: 'google',
                status: 'connected',
                accountEmail,
                refreshTokenEncrypted: encryptedTokenData.encrypted,
                refreshTokenIv: encryptedTokenData.iv,
                refreshTokenAuthTag: encryptedTokenData.authTag,
                connectedAt: Timestamp.now(),
                updatedAt: Timestamp.now(),
            },
            { merge: true }
        );

        redirectToFrontend(res, 'connected');
    } catch (error) {
        console.error('Google Drive OAuth callback error:', error);

        redirectToFrontend(
            res,
            'error',
            'Unable to complete Google Drive connection'
        );
    }
});

// Get Google Drive connection status
router.get(
    '/status',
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

            const integrationRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('integrations')
                .doc('googleDrive');

            const snapshot = await integrationRef.get();
            const integration = snapshot.data();

            const connected =
                snapshot.exists &&
                integration?.status === 'connected' &&
                typeof integration.refreshTokenEncrypted === 'string' &&
                typeof integration.refreshTokenIv === 'string' &&
                typeof integration.refreshTokenAuthTag === 'string';

            const connectedAt = integration?.connectedAt;

            res.status(200).json({
                success: true,
                connected,
                accountEmail: connected
                    ? integration?.accountEmail ?? null
                    : null,
                connectedAt:
                    connected && connectedAt?.toDate
                        ? connectedAt.toDate().toISOString()
                        : null,
            });
        } catch (error) {
            console.error('Google Drive status error:', error);

            res.status(500).json({
                success: false,
                message: 'Unable to get Google Drive status',
            });
        }
    }
);

// Disconnect Google Drive without deleting Drive files
router.post(
    '/disconnect',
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

            const integrationRef = db
                .collection('schools')
                .doc(schoolId)
                .collection('integrations')
                .doc('googleDrive');

            const snapshot = await integrationRef.get();

            if (!snapshot.exists) {
                res.status(200).json({
                    success: true,
                    connected: false,
                    message: 'Google Drive is already disconnected',
                });
                return;
            }

            const integration = snapshot.data();

            if (
                !integration?.refreshTokenEncrypted ||
                !integration?.refreshTokenIv ||
                !integration?.refreshTokenAuthTag
            ) {
                res.status(409).json({
                    success: false,
                    message: 'Google Drive connection record is incomplete. Please contact support.',
                });
                return;
            }

            const refreshToken = decryptGoogleToken({
                encrypted: integration.refreshTokenEncrypted,
                iv: integration.refreshTokenIv,
                authTag: integration.refreshTokenAuthTag,
            });

            const oauthClient = getOAuthClient();

            // Revoke Google's refresh token first
            await oauthClient.revokeToken(refreshToken);

            // Delete only RamyaEdu's integration record.
            // Files already stored in Google Drive are not deleted.
            await integrationRef.delete();

            res.status(200).json({
                success: true,
                connected: false,
                message: 'Google Drive disconnected successfully. Your existing Drive files are safe.',
            });
        } catch (error) {
            console.error('Google Drive disconnect error:', error);

            res.status(500).json({
                success: false,
                message: 'Unable to disconnect Google Drive. Please try again.',
            });
        }
    }
);

export default router;
