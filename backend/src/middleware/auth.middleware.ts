
import type { Request, Response, NextFunction } from 'express';
import { auth } from '../config/firebase.js';

export type UserRole =
    | 'super_admin'
    | 'school_admin'
    | 'teacher'
    | 'student'
    | 'parent'
    | 'non_teaching_staff';

export interface AuthenticatedRequest extends Request {
    user?: {
        uid: string;
        email?: string;
        emailVerified: boolean;
        role?: string;
    };
}

export const verifyFirebaseToken = async (
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction
): Promise<void> => {
    try {
        const authorization = req.headers.authorization;

        if (!authorization || !authorization.startsWith('Bearer ')) {
            res.status(401).json({
                success: false,
                message: 'Authentication token is required',
            });
            return;
        }

        const token = authorization.split(' ')[1];

        if (!token) {
            res.status(401).json({
                success: false,
                message: 'Invalid authentication token',
            });
            return;
        }

        const decodedToken = await auth.verifyIdToken(token);

        req.user = {
            uid: decodedToken.uid,
            email: decodedToken.email,
            emailVerified: decodedToken.email_verified ?? false,
            role:
                typeof decodedToken.role === 'string'
                    ? decodedToken.role
                    : undefined,
        };

        next();
    } catch (error) {
        console.error('Authentication verification failed:', error);

        res.status(401).json({
            success: false,
            message: 'Invalid or expired authentication token',
        });
    }
};

export const requireRole = (...allowedRoles: UserRole[]) => {
    return (
        req: AuthenticatedRequest,
        res: Response,
        next: NextFunction
    ): void => {
        if (!req.user) {
            res.status(401).json({
                success: false,
                message: 'Authentication required',
            });
            return;
        }

        if (
            !req.user.role ||
            !allowedRoles.includes(req.user.role as UserRole)
        ) {
            res.status(403).json({
                success: false,
                message: 'You do not have permission to access this resource',
            });
            return;
        }

        next();
    };
};
