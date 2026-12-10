
import { google } from 'googleapis';
import 'dotenv/config';

const clientId = process.env.GOOGLE_CLIENT_ID;
const clientSecret = process.env.GOOGLE_CLIENT_SECRET;
const redirectUri = process.env.GOOGLE_REDIRECT_URI;

if (!clientId || !clientSecret || !redirectUri) {
    throw new Error(
        'Google Drive OAuth environment variables are missing.'
    );
}

export const googleOAuthClient = new google.auth.OAuth2(
    clientId,
    clientSecret,
    redirectUri
);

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
