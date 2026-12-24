
import 'dotenv/config';

import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';

import { db } from './config/firebase.js';

import authRoutes from './routes/auth.routes.js';
import superAdminRoutes from './routes/super-admin.routes.js';
import schoolsRoutes from './routes/schools.routes.js';
import studentsRoutes from './routes/students.routes.js';
import dashboardSettingsRoutes from './routes/dashboard-and-settings.routes.js';
import academicsRoutes from './routes/academics.routes.js';
import operationsRoutes from './routes/operations.routes.js';
import campusRoutes from './routes/campus.routes.js';
import teacherRoutes from './routes/teacher.routes.js';
import studentPortalRoutes from './routes/student-portal.routes.js';
import parentPortalRoutes from './routes/parent-portal.routes.js';
import staffPortalRoutes from './routes/staff-portal.routes.js';

import googleDriveRoutes from './routes/google-drive.routes.js';
import googleDriveUploadRoutes from './routes/google-drive-upload.routes.js';
import googleDriveAssetsRoutes from './routes/google-drive-assets.routes.js';
import googleDriveDocumentsRoutes from './routes/google-drive-documents.routes.js';
const app = express();
app.set('trust proxy', 1);

const PORT = Number(process.env.PORT) || 5000;

app.use(helmet());

const allowedOrigins = (
    process.env.FRONTEND_URL || 'http://localhost:5173'
)
    .split(',')
    .map((origin) => origin.trim());

app.use(
    cors({
        origin: allowedOrigins,
        credentials: true,
    })
);

app.use(express.json({ limit: '1mb' }));

app.use(
    rateLimit({
        windowMs: 15 * 60 * 1000,
        limit: 100,
        standardHeaders: 'draft-7',
        legacyHeaders: false,
    })
);

// Authentication
app.use('/api/auth', authRoutes);

// Super Admin
app.use('/api/super-admin', superAdminRoutes);

// Schools
app.use('/api/schools', schoolsRoutes);

// Students
app.use('/api/students', studentsRoutes);

// School Admin ERP Modules
app.use('/api/school-admin', dashboardSettingsRoutes);
app.use('/api/academics', academicsRoutes);
app.use('/api/operations', operationsRoutes);
app.use('/api/campus', campusRoutes);
app.use('/api/teacher', teacherRoutes);
app.use('/api/student-portal', studentPortalRoutes);
app.use('/api/parent-portal', parentPortalRoutes);
app.use('/api/staff-portal', staffPortalRoutes);

// Google Drive
app.use('/api/google-drive', googleDriveRoutes);
app.use('/api/google-drive', googleDriveUploadRoutes);
app.use('/api/google-drive/assets', googleDriveAssetsRoutes);
app.use('/api/google-drive/documents', googleDriveDocumentsRoutes);

// Welcome Route
app.get('/', (_req, res) => {
    res.json({
        success: true,
        message: 'Welcome to RamyaEdu API',
        version: '1.0.0',
    });
});

// Backend Health Check
app.get('/api/health', (_req, res) => {
    res.status(200).json({
        success: true,
        message: 'RamyaEdu Backend is running successfully',
        service: 'RamyaEdu API',
        environment: process.env.NODE_ENV || 'development',
        timestamp: new Date().toISOString(),
    });
});

// Firebase Health Check
app.get('/api/health/firebase', async (_req, res) => {
    try {
        const snapshot = await db.doc('_system/health').get();

        res.status(200).json({
            success: true,
            service: 'Firebase Firestore',
            connected: true,
            projectId: process.env.FIREBASE_PROJECT_ID,
            healthDocumentExists: snapshot.exists,
            message: 'Firestore connection successful',
        });
    } catch (error) {
        console.error('Firestore connection failed:', error);

        res.status(503).json({
            success: false,
            service: 'Firebase Firestore',
            connected: false,
            message: 'Firestore connection failed',
        });
    }
});

// Start Server
app.listen(PORT, () => {
    console.log('====================================');
    console.log('       RAMYAEDU BACKEND SERVER');
    console.log('====================================');
    console.log(`Server: http://localhost:${PORT}`);
    console.log(`Health: http://localhost:${PORT}/api/health`);
    console.log(`Super Admin API: http://localhost:${PORT}/api/super-admin/dashboard`);
    console.log(`Schools API: http://localhost:${PORT}/api/schools`);
    console.log(`Google Drive API: http://localhost:${PORT}/api/google-drive`);
    console.log('Status: Running');
    console.log('====================================');
});
