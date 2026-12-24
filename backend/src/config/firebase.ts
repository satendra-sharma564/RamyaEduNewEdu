
import 'dotenv/config';

import {
    applicationDefault,
    cert,
    getApps,
    initializeApp,
} from 'firebase-admin/app';

import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';

const projectId = process.env.FIREBASE_PROJECT_ID;

if (!projectId) {
    throw new Error('FIREBASE_PROJECT_ID is missing in .env');
}

const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON?.trim();

if (!serviceAccountJson && !process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    throw new Error(
        'Either FIREBASE_SERVICE_ACCOUNT_JSON or GOOGLE_APPLICATION_CREDENTIALS is missing in .env'
    );
}

const credential = serviceAccountJson
    ? cert(JSON.parse(serviceAccountJson))
    : applicationDefault();

const firebaseApp =
    getApps().length > 0
        ? getApps()[0]!
        : initializeApp({
            credential,
            projectId,
        });

export const auth = getAuth(firebaseApp);
export const db = getFirestore(firebaseApp);

console.log('Firebase Admin SDK initialized successfully');
