
import { Router } from 'express';

import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';

const router = Router();

// Super Admin Dashboard API
router.get(
    '/dashboard',
    verifyFirebaseToken,
    requireRole('super_admin'),
    (req, res) => {
        const authenticatedReq = req as AuthenticatedRequest;

        res.status(200).json({
            success: true,
            message: 'Super Admin access verified successfully',
            dashboard: {
                title: 'RamyaEdu Super Admin Dashboard',
                user: {
                    uid: authenticatedReq.user?.uid,
                    email: authenticatedReq.user?.email,
                    role: authenticatedReq.user?.role,
                },
                modules: [
                    'School Management',
                    'User Management',
                    'Subscription Management',
                    'Payment Management',
                    'Platform Settings',
                ],
            },
        });
    }
);

export default router;
