
import 'dotenv/config';

import {
    applicationDefault,
    getApps,
    initializeApp,
} from 'firebase-admin/app';

import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';

const projectId = process.env.FIREBASE_PROJECT_ID;

if (!projectId) {
    throw new Error('FIREBASE_PROJECT_ID is missing in .env');
}

if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    throw new Error('GOOGLE_APPLICATION_CREDENTIALS is missing in .env');
}

const firebaseApp =
    getApps().length > 0
        ? getApps()[0]!
        : initializeApp({
            credential: applicationDefault(),
            projectId,
        });

export const auth = getAuth(firebaseApp);
export const db = getFirestore(firebaseApp);

console.log('Firebase Admin SDK initialized successfully');
