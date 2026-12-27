
import { google } from 'googleapis';
import 'dotenv/config';

export function cleanEnvValue(raw: string | undefined): string {
    if (!raw) return '';
    return raw.trim().replace(/^(['"])(.*)\1$/, '$2').trim();
}

const clientId = cleanEnvValue(process.env.GOOGLE_CLIENT_ID);
const clientSecret = cleanEnvValue(process.env.GOOGLE_CLIENT_SECRET);
const redirectUri = cleanEnvValue(process.env.GOOGLE_REDIRECT_URI);

if (!clientId || !clientSecret || !redirectUri) {
    throw new Error(
        'Google Drive OAuth environment variables are missing.'
    );
}

export function createGoogleOAuthClient() {
    return new google.auth.OAuth2(
        cleanEnvValue(process.env.GOOGLE_CLIENT_ID) || clientId,
        cleanEnvValue(process.env.GOOGLE_CLIENT_SECRET) || clientSecret,
        cleanEnvValue(process.env.GOOGLE_REDIRECT_URI) || redirectUri
    );
}

export const googleOAuthClient = createGoogleOAuthClient();

export const GOOGLE_DRIVE_SCOPES = [
    'openid',
    'email',
    'profile',
    'https://www.googleapis.com/auth/drive.file',
];

export const getGoogleDriveClient = (refreshToken: string) => {
    const oauthClient = new google.auth.OAuth2(
        clientId,
        clientSecret,
        redirectUri
    );

    oauthClient.setCredentials({
        refresh_token: refreshToken,
    });

    return google.drive({
        version: 'v3',
        auth: oauthClient,
    });
};
