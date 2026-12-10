
import 'dotenv/config';

import { auth, db } from '../config/firebase.js';

const SUPER_ADMIN_EMAIL = 'satendrasharma@gmail.com';

async function createSuperAdmin() {
    try {
        // Firebase user खोजें
        const user = await auth.getUserByEmail(SUPER_ADMIN_EMAIL);

        // Super Admin role assign करें
        await auth.setCustomUserClaims(user.uid, {
            role: 'super_admin',
        });

        // Firestore में Super Admin profile बनाएँ
        await db.collection('users').doc(user.uid).set(
            {
                uid: user.uid,
                name: user.displayName || 'Super Admin',
                email: user.email,
                role: 'super_admin',
                schoolId: null,
                status: 'active',
                createdAt: new Date(),
                updatedAt: new Date(),
            },
            { merge: true }
        );

        console.log('--------------------------------');
        console.log('SUPER ADMIN CREATED SUCCESSFULLY');
        console.log('Email:', user.email);
        console.log('UID:', user.uid);
        console.log('Role: super_admin');
        console.log('--------------------------------');
    } catch (error) {
        console.error('Super Admin setup failed:', error);
        process.exitCode = 1;
    }
}

createSuperAdmin();
