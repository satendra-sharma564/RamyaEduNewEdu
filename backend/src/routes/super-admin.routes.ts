import { randomBytes } from 'crypto';
import { Router, type Response } from 'express';
import { Timestamp } from 'firebase-admin/firestore';
import { z } from 'zod';

import { db } from '../config/firebase.js';
import {
    verifyFirebaseToken,
    requireRole,
    type AuthenticatedRequest,
} from '../middleware/auth.middleware.js';
import {
    computeSchoolAccessState,
    reactivateSchoolOnSubscriptionGrant,
    type RawSubscriptionRecord,
} from '../utils/subscription-enforcement.js';

const router = Router();

const isoDateString = z
    .string()
    .trim()
    .regex(/^\d{4}-\d{2}-\d{2}$/, 'Date must be YYYY-MM-DD');

export const subscriptionBaseSchema = z.object({
    schoolId: z.string().trim().min(2).max(60),
    schoolName: z.string().trim().min(2).max(160),
    planName: z.string().trim().min(2).max(80),
    amount: z.coerce.number().min(0).max(10000000),
    currency: z.string().trim().min(1).max(8).default('INR'),
    billingCycle: z
        .enum(['Annual', 'Quarterly', 'Monthly', 'Custom'])
        .default('Annual'),
    startDate: isoDateString,
    expiryDate: isoDateString,
    status: z
        .enum(['Active', 'Trial', 'Expired', 'Cancelled'])
        .default('Active'),
    autoRenew: z.boolean().default(false),
    gracePeriodDays: z.coerce
        .number()
        .int()
        .min(0)
        .max(365)
        .nullable()
        .optional(),
    notes: z.string().trim().max(400).optional().default(''),
});

export const subscriptionSchema = subscriptionBaseSchema.refine(
    (data) => data.expiryDate >= data.startDate,
    {
        message: 'Expiry date must be on or after start date',
        path: ['expiryDate'],
    }
);

export const subscriptionRenewSchema = z
    .object({
        startDate: isoDateString,
        expiryDate: isoDateString,
        planName: z.string().trim().min(2).max(80).optional(),
        amount: z.coerce.number().min(0).max(10000000).optional(),
        billingCycle: z
            .enum(['Annual', 'Quarterly', 'Monthly', 'Custom'])
            .optional(),
        autoRenew: z.boolean().optional(),
        gracePeriodDays: z.coerce
            .number()
            .int()
            .min(0)
            .max(365)
            .nullable()
            .optional(),
        notes: z.string().trim().max(400).optional(),
    })
    .refine((data) => data.expiryDate >= data.startDate, {
        message: 'New expiry date must be on or after start date',
        path: ['expiryDate'],
    });

export const licenseSchema = z.object({
    schoolId: z.string().trim().min(2).max(60),
    schoolName: z.string().trim().min(2).max(160),
    planName: z.string().trim().min(2).max(80),
    licenseKey: z.string().trim().max(64).optional().default(''),
    expiryDate: z.string().trim().min(8).max(30),
    maxHosts: z.coerce.number().int().min(1).max(100).default(1),
    status: z
        .enum(['Active', 'Suspended', 'Expired', 'Revoked'])
        .default('Active'),
    notes: z.string().trim().max(300).optional().default(''),
});

export const paymentSchema = z.object({
    schoolId: z.string().trim().min(2).max(60),
    schoolName: z.string().trim().min(2).max(160),
    subscriptionId: z.string().trim().max(80).optional().default(''),
    planName: z.string().trim().min(1).max(80),
    amount: z.coerce.number().min(0).max(10000000),
    currency: z.string().trim().min(1).max(8).default('INR'),
    paymentMethod: z
        .enum(['Razorpay', 'UPI', 'Bank Transfer', 'Card', 'Cash'])
        .default('Razorpay'),
    referenceNo: z.string().trim().max(120).optional().default(''),
    status: z
        .enum(['Paid', 'Pending', 'Failed', 'Refunded'])
        .default('Pending'),
    notes: z.string().trim().max(300).optional().default(''),
});

export const supportTicketSchema = z.object({
    schoolId: z.string().trim().min(2).max(60),
    schoolName: z.string().trim().min(2).max(160),
    subject: z.string().trim().min(3).max(160),
    description: z.string().trim().min(4).max(1500),
    category: z
        .enum(['Technical', 'Billing', 'Google Drive', 'Licensing', 'General'])
        .default('Technical'),
    priority: z
        .enum(['Low', 'Medium', 'High', 'Critical'])
        .default('Medium'),
    status: z
        .enum(['Open', 'In Progress', 'Resolved', 'Closed'])
        .default('Open'),
    resolutionNote: z.string().trim().max(600).optional().default(''),
});

export const platformSettingsSchema = z.object({
    platformName: z.string().trim().min(2).max(100),
    supportEmail: z.string().trim().email('Valid support email required'),
    supportPhone: z.string().trim().min(7).max(24),
    defaultCurrency: z.string().trim().min(1).max(8),
    defaultTrialDays: z.coerce.number().int().min(0).max(365),
    defaultGraceDays: z.coerce.number().int().min(0).max(90),
    maintenanceMode: z.boolean().default(false),
    allowNewRegistrations: z.boolean().default(true),
});

export function generateLicenseKey(schoolId: string): string {
    const cleanCode = schoolId
        .toUpperCase()
        .replace(/[^A-Z0-9]/g, '')
        .slice(0, 6)
        .padEnd(3, 'X');
    const year = new Date().getFullYear();
    const token = randomBytes(4).toString('hex').toUpperCase();
    return `RAMYA-${cleanCode}-${year}-${token}`;
}

function sendError(res: Response, message: string, status = 400): void {
    res.status(status).json({ success: false, message });
}

function paramId(raw: string | string[] | undefined): string {
    return Array.isArray(raw) ? raw[0] ?? '' : raw ?? '';
}

function toIso(ts: unknown): string | null {
    if (
        ts &&
        typeof ts === 'object' &&
        'toDate' in ts &&
        typeof (ts as { toDate?: () => Date }).toDate === 'function'
    ) {
        return (ts as { toDate: () => Date }).toDate().toISOString();
    }
    return typeof ts === 'string' && ts ? ts : null;
}

// GET /api/super-admin/dashboard - Live central platform overview
router.get(
    '/dashboard',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const authenticatedReq = req as AuthenticatedRequest;
            const [
                schoolsSnap,
                subsSnap,
                licensesSnap,
                paymentsSnap,
                ticketsSnap,
            ] = await Promise.all([
                db.collection('schools').get(),
                db.collection('subscriptions').get(),
                db.collection('licenses').get(),
                db.collection('payment_transactions').get(),
                db.collection('support_tickets').get(),
            ]);

            const totalSchools = schoolsSnap.size;
            const activeSchools = schoolsSnap.docs.filter(
                (d) => String(d.data().status ?? 'active').toLowerCase() === 'active'
            ).length;

            const activeSubscriptions = subsSnap.docs.filter(
                (d) => String(d.data().status ?? '') === 'Active'
            ).length;

            const activeLicenses = licensesSnap.docs.filter(
                (d) => String(d.data().status ?? '') === 'Active'
            ).length;

            let totalRevenue = 0;
            let pendingPayments = 0;
            for (const doc of paymentsSnap.docs) {
                const d = doc.data();
                const amount = Number(d.amount ?? 0);
                const status = String(d.status ?? 'Pending');
                if (status === 'Paid') {
                    totalRevenue += amount;
                } else if (status === 'Pending') {
                    pendingPayments++;
                }
            }

            const openTickets = ticketsSnap.docs.filter((d) => {
                const st = String(d.data().status ?? 'Open');
                return st === 'Open' || st === 'In Progress';
            }).length;

            const recentActivities: Array<{
                title: string;
                category: string;
                timestamp: string | null;
            }> = [];

            for (const doc of schoolsSnap.docs) {
                const d = doc.data();
                recentActivities.push({
                    title: `School registered: ${String(d.name ?? doc.id)} (${doc.id})`,
                    category: 'School',
                    timestamp: toIso(d.createdAt),
                });
            }
            for (const doc of paymentsSnap.docs) {
                const d = doc.data();
                recentActivities.push({
                    title: `Payment ${String(d.status ?? 'Pending')}: ${String(
                        d.schoolName ?? d.schoolId ?? ''
                    )} (${String(d.currency ?? 'INR')} ${Number(d.amount ?? 0)})`,
                    category: 'Payment',
                    timestamp: toIso(d.updatedAt ?? d.createdAt),
                });
            }
            for (const doc of ticketsSnap.docs) {
                const d = doc.data();
                recentActivities.push({
                    title: `Ticket (${String(d.status ?? 'Open')}): ${String(
                        d.subject ?? ''
                    )}`,
                    category: 'Ticket',
                    timestamp: toIso(d.updatedAt ?? d.createdAt),
                });
            }

            recentActivities.sort((a, b) =>
                (b.timestamp ?? '').localeCompare(a.timestamp ?? '')
            );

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
                    totalSchools,
                    activeSchools,
                    activeSubscriptions,
                    activeLicenses,
                    totalRevenue,
                    pendingPayments,
                    openTickets,
                    recentActivities: recentActivities.slice(0, 8),
                    modules: [
                        'School Management',
                        'Subscription Management',
                        'License Management',
                        'Payment Management',
                        'Reports & Analytics',
                        'Support Tickets',
                        'Platform Settings',
                    ],
                },
            });
        } catch (error) {
            console.error('Super Admin dashboard error:', error);
            sendError(res, 'Unable to load Super Admin dashboard', 500);
        }
    }
);

// --- SUBSCRIPTIONS ---
router.get(
    '/subscriptions',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (_req, res) => {
        try {
            const [snap, settingsSnap, schoolsSnap] = await Promise.all([
                db.collection('subscriptions').orderBy('createdAt', 'desc').get(),
                db.collection('platform_settings').doc('general').get(),
                db.collection('schools').get(),
            ]);
            const policy = settingsSnap.exists ? settingsSnap.data() ?? {} : {};
            const defaultGrace = Number(policy.defaultGraceDays ?? 15);
            const defaultTrial = Number(policy.defaultTrialDays ?? 14);
            const schoolStatusById = new Map<string, string>();
            for (const sd of schoolsSnap.docs) {
                const st = String(sd.data().status ?? 'active');
                schoolStatusById.set(sd.id.toLowerCase(), st);
                const code = String(sd.data().schoolCode ?? '').trim();
                if (code) schoolStatusById.set(code.toLowerCase(), st);
            }

            const allSubs: RawSubscriptionRecord[] = snap.docs.map((d) => ({
                id: d.id,
                ...(d.data() as Record<string, unknown>),
            }));

            const items = snap.docs.map((d) => {
                const data = d.data();
                const sid = String(data.schoolId ?? '').trim();
                const access = computeSchoolAccessState({
                    schoolId: sid,
                    schoolStatus:
                        schoolStatusById.get(sid.toLowerCase()) ?? 'active',
                    subscriptions: allSubs,
                    platformPolicy: {
                        defaultTrialDays: defaultTrial,
                        defaultGraceDays: defaultGrace,
                    },
                });
                return {
                    id: d.id,
                    ...data,
                    effectiveGraceDays:
                        data.gracePeriodDays ?? defaultGrace,
                    accessMode: access.accessMode,
                    readOnlyEndsOn: access.readOnlyEndsOn,
                    graceDaysRemaining: access.graceDaysRemaining,
                    createdAt: toIso(data.createdAt),
                    updatedAt: toIso(data.updatedAt),
                    renewedAt: toIso(data.renewedAt),
                };
            });

            res.status(200).json({
                success: true,
                defaultGraceDays: defaultGrace,
                subscriptions: items,
            });
        } catch (error) {
            console.error('List subscriptions error:', error);
            sendError(res, 'Unable to load subscriptions', 500);
        }
    }
);

router.post(
    '/subscriptions',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const parsed = subscriptionSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid subscription details'
                );
                return;
            }

            const now = Timestamp.now();
            const docRef = db.collection('subscriptions').doc();
            const payload = {
                ...parsed.data,
                gracePeriodDays: parsed.data.gracePeriodDays ?? null,
                createdBy: (req as AuthenticatedRequest).user?.uid ?? '',
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            if (
                parsed.data.status === 'Active' ||
                parsed.data.status === 'Trial'
            ) {
                await reactivateSchoolOnSubscriptionGrant(parsed.data.schoolId);
            }

            res.status(201).json({
                success: true,
                subscription: {
                    id: docRef.id,
                    ...payload,
                    createdAt: now.toDate().toISOString(),
                    updatedAt: now.toDate().toISOString(),
                },
            });
        } catch (error) {
            console.error('Create subscription error:', error);
            sendError(res, 'Unable to create subscription', 500);
        }
    }
);

router.patch(
    '/subscriptions/:id/status',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const id = paramId(req.params.id);
            const status = String(req.body?.status ?? '');
            if (!['Active', 'Trial', 'Expired', 'Cancelled'].includes(status)) {
                sendError(res, 'Invalid subscription status');
                return;
            }
            const docRef = db.collection('subscriptions').doc(id);
            const existingSnap = await docRef.get();
            if (!existingSnap.exists) {
                sendError(res, 'Subscription not found', 404);
                return;
            }
            const now = Timestamp.now();
            await docRef.update({ status, updatedAt: now });
            if (status === 'Active' || status === 'Trial') {
                await reactivateSchoolOnSubscriptionGrant(
                    String(existingSnap.data()?.schoolId ?? '')
                );
            }
            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                subscription: {
                    id,
                    ...refreshed.data(),
                    createdAt: toIso(refreshed.data()?.createdAt),
                    updatedAt: toIso(refreshed.data()?.updatedAt),
                    renewedAt: toIso(refreshed.data()?.renewedAt),
                },
            });
        } catch (error) {
            console.error('Update subscription status error:', error);
            sendError(res, 'Unable to update subscription', 500);
        }
    }
);

router.put(
    '/subscriptions/:id',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const id = paramId(req.params.id);
            const docRef = db.collection('subscriptions').doc(id);
            if (!(await docRef.get()).exists) {
                sendError(res, 'Subscription not found', 404);
                return;
            }

            const parsed = subscriptionSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid subscription details'
                );
                return;
            }

            const now = Timestamp.now();
            const updates = {
                ...parsed.data,
                gracePeriodDays: parsed.data.gracePeriodDays ?? null,
                updatedBy: (req as AuthenticatedRequest).user?.uid ?? '',
                updatedAt: now,
            };
            await docRef.update(updates);
            if (
                parsed.data.status === 'Active' ||
                parsed.data.status === 'Trial'
            ) {
                await reactivateSchoolOnSubscriptionGrant(parsed.data.schoolId);
            }
            const refreshed = await docRef.get();

            res.status(200).json({
                success: true,
                subscription: {
                    id,
                    ...refreshed.data(),
                    createdAt: toIso(refreshed.data()?.createdAt),
                    updatedAt: toIso(refreshed.data()?.updatedAt),
                    renewedAt: toIso(refreshed.data()?.renewedAt),
                },
            });
        } catch (error) {
            console.error('Edit subscription error:', error);
            sendError(res, 'Unable to update subscription', 500);
        }
    }
);

router.post(
    '/subscriptions/:id/renew',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const id = paramId(req.params.id);
            const docRef = db.collection('subscriptions').doc(id);
            const snap = await docRef.get();
            if (!snap.exists) {
                sendError(res, 'Subscription not found', 404);
                return;
            }

            const parsed = subscriptionRenewSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid renewal details'
                );
                return;
            }

            const now = Timestamp.now();
            const updates: Record<string, unknown> = {
                startDate: parsed.data.startDate,
                expiryDate: parsed.data.expiryDate,
                status: 'Active',
                renewedBy: (req as AuthenticatedRequest).user?.uid ?? '',
                renewedAt: now,
                updatedAt: now,
            };
            if (parsed.data.planName !== undefined) {
                updates.planName = parsed.data.planName;
            }
            if (parsed.data.amount !== undefined) {
                updates.amount = parsed.data.amount;
            }
            if (parsed.data.billingCycle !== undefined) {
                updates.billingCycle = parsed.data.billingCycle;
            }
            if (parsed.data.autoRenew !== undefined) {
                updates.autoRenew = parsed.data.autoRenew;
            }
            if (parsed.data.gracePeriodDays !== undefined) {
                updates.gracePeriodDays = parsed.data.gracePeriodDays;
            }
            if (parsed.data.notes !== undefined) {
                updates.notes = parsed.data.notes;
            }

            await docRef.update(updates);
            await reactivateSchoolOnSubscriptionGrant(
                String(snap.data()?.schoolId ?? '')
            );
            const refreshed = await docRef.get();

            res.status(200).json({
                success: true,
                subscription: {
                    id,
                    ...refreshed.data(),
                    createdAt: toIso(refreshed.data()?.createdAt),
                    updatedAt: toIso(refreshed.data()?.updatedAt),
                    renewedAt: toIso(refreshed.data()?.renewedAt),
                },
            });
        } catch (error) {
            console.error('Renew subscription error:', error);
            sendError(res, 'Unable to renew subscription', 500);
        }
    }
);

router.delete(
    '/subscriptions/:id',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const docRef = db.collection('subscriptions').doc(paramId(req.params.id));
            if (!(await docRef.get()).exists) {
                sendError(res, 'Subscription not found', 404);
                return;
            }
            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete subscription error:', error);
            sendError(res, 'Unable to delete subscription', 500);
        }
    }
);

// --- LICENSES ---
router.get(
    '/licenses',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (_req, res) => {
        try {
            const snap = await db
                .collection('licenses')
                .orderBy('createdAt', 'desc')
                .get();
            res.status(200).json({
                success: true,
                licenses: snap.docs.map((d) => ({
                    id: d.id,
                    ...d.data(),
                    createdAt: toIso(d.data().createdAt),
                    updatedAt: toIso(d.data().updatedAt),
                })),
            });
        } catch (error) {
            console.error('List licenses error:', error);
            sendError(res, 'Unable to load licenses', 500);
        }
    }
);

router.post(
    '/licenses',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const parsed = licenseSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid license payload'
                );
                return;
            }

            const now = Timestamp.now();
            const docRef = db.collection('licenses').doc();
            const licenseKey = parsed.data.licenseKey?.trim()
                ? parsed.data.licenseKey.trim().toUpperCase()
                : generateLicenseKey(parsed.data.schoolId);

            const payload = {
                ...parsed.data,
                licenseKey,
                issuedBy: (req as AuthenticatedRequest).user?.uid ?? '',
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                license: {
                    id: docRef.id,
                    ...payload,
                    createdAt: now.toDate().toISOString(),
                    updatedAt: now.toDate().toISOString(),
                },
            });
        } catch (error) {
            console.error('Issue license error:', error);
            sendError(res, 'Unable to issue license', 500);
        }
    }
);

router.patch(
    '/licenses/:id/status',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const id = paramId(req.params.id);
            const status = String(req.body?.status ?? '');
            if (!['Active', 'Suspended', 'Expired', 'Revoked'].includes(status)) {
                sendError(res, 'Invalid license status');
                return;
            }
            const docRef = db.collection('licenses').doc(id);
            if (!(await docRef.get()).exists) {
                sendError(res, 'License not found', 404);
                return;
            }
            const now = Timestamp.now();
            await docRef.update({ status, updatedAt: now });
            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                license: {
                    id,
                    ...refreshed.data(),
                    createdAt: toIso(refreshed.data()?.createdAt),
                    updatedAt: toIso(refreshed.data()?.updatedAt),
                },
            });
        } catch (error) {
            console.error('Update license status error:', error);
            sendError(res, 'Unable to update license', 500);
        }
    }
);

router.delete(
    '/licenses/:id',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const docRef = db.collection('licenses').doc(paramId(req.params.id));
            if (!(await docRef.get()).exists) {
                sendError(res, 'License not found', 404);
                return;
            }
            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete license error:', error);
            sendError(res, 'Unable to delete license', 500);
        }
    }
);

// --- PAYMENTS ---
router.get(
    '/payments',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (_req, res) => {
        try {
            const snap = await db
                .collection('payment_transactions')
                .orderBy('createdAt', 'desc')
                .get();
            res.status(200).json({
                success: true,
                payments: snap.docs.map((d) => ({
                    id: d.id,
                    ...d.data(),
                    createdAt: toIso(d.data().createdAt),
                    updatedAt: toIso(d.data().updatedAt),
                })),
            });
        } catch (error) {
            console.error('List payments error:', error);
            sendError(res, 'Unable to load payments', 500);
        }
    }
);

router.post(
    '/payments',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const parsed = paymentSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid payment record'
                );
                return;
            }
            const now = Timestamp.now();
            const docRef = db.collection('payment_transactions').doc();
            const payload = {
                ...parsed.data,
                recordedBy: (req as AuthenticatedRequest).user?.uid ?? '',
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                payment: {
                    id: docRef.id,
                    ...payload,
                    createdAt: now.toDate().toISOString(),
                    updatedAt: now.toDate().toISOString(),
                },
            });
        } catch (error) {
            console.error('Create payment error:', error);
            sendError(res, 'Unable to record payment', 500);
        }
    }
);

router.patch(
    '/payments/:id/status',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const id = paramId(req.params.id);
            const status = String(req.body?.status ?? '');
            if (!['Paid', 'Pending', 'Failed', 'Refunded'].includes(status)) {
                sendError(res, 'Invalid payment status');
                return;
            }
            const docRef = db.collection('payment_transactions').doc(id);
            if (!(await docRef.get()).exists) {
                sendError(res, 'Payment transaction not found', 404);
                return;
            }
            const now = Timestamp.now();
            await docRef.update({ status, updatedAt: now });
            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                payment: {
                    id,
                    ...refreshed.data(),
                    createdAt: toIso(refreshed.data()?.createdAt),
                    updatedAt: toIso(refreshed.data()?.updatedAt),
                },
            });
        } catch (error) {
            console.error('Update payment status error:', error);
            sendError(res, 'Unable to update payment', 500);
        }
    }
);

router.delete(
    '/payments/:id',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const docRef = db
                .collection('payment_transactions')
                .doc(paramId(req.params.id));
            if (!(await docRef.get()).exists) {
                sendError(res, 'Payment not found', 404);
                return;
            }
            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete payment error:', error);
            sendError(res, 'Unable to delete payment', 500);
        }
    }
);

// --- REPORTS & ANALYTICS ---
router.get(
    '/analytics',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (_req, res) => {
        try {
            const [schoolsSnap, subsSnap, licensesSnap, paymentsSnap, ticketsSnap] =
                await Promise.all([
                    db.collection('schools').get(),
                    db.collection('subscriptions').get(),
                    db.collection('licenses').get(),
                    db.collection('payment_transactions').get(),
                    db.collection('support_tickets').get(),
                ]);

            const schoolStatus = { active: 0, inactive: 0 };
            for (const d of schoolsSnap.docs) {
                const st = String(d.data().status ?? 'active').toLowerCase();
                if (st === 'active') schoolStatus.active++;
                else schoolStatus.inactive++;
            }

            const subscriptionBreakdown: Record<string, number> = {};
            const planBreakdown: Record<string, number> = {};
            for (const d of subsSnap.docs) {
                const st = String(d.data().status ?? 'Active');
                const plan = String(d.data().planName ?? 'Standard');
                subscriptionBreakdown[st] = (subscriptionBreakdown[st] ?? 0) + 1;
                planBreakdown[plan] = (planBreakdown[plan] ?? 0) + 1;
            }

            const licenseBreakdown: Record<string, number> = {};
            for (const d of licensesSnap.docs) {
                const st = String(d.data().status ?? 'Active');
                licenseBreakdown[st] = (licenseBreakdown[st] ?? 0) + 1;
            }

            const revenueSummary = {
                paidAmount: 0,
                pendingAmount: 0,
                refundedAmount: 0,
                paidCount: 0,
                pendingCount: 0,
                failedCount: 0,
            };
            for (const d of paymentsSnap.docs) {
                const amount = Number(d.data().amount ?? 0);
                const st = String(d.data().status ?? 'Pending');
                if (st === 'Paid') {
                    revenueSummary.paidAmount += amount;
                    revenueSummary.paidCount++;
                } else if (st === 'Pending') {
                    revenueSummary.pendingAmount += amount;
                    revenueSummary.pendingCount++;
                } else if (st === 'Refunded') {
                    revenueSummary.refundedAmount += amount;
                } else if (st === 'Failed') {
                    revenueSummary.failedCount++;
                }
            }

            const ticketBreakdown: Record<string, number> = {};
            for (const d of ticketsSnap.docs) {
                const st = String(d.data().status ?? 'Open');
                ticketBreakdown[st] = (ticketBreakdown[st] ?? 0) + 1;
            }

            res.status(200).json({
                success: true,
                analytics: {
                    totalSchools: schoolsSnap.size,
                    schoolStatus,
                    subscriptionBreakdown,
                    planBreakdown,
                    licenseBreakdown,
                    revenueSummary,
                    ticketBreakdown,
                },
            });
        } catch (error) {
            console.error('Analytics error:', error);
            sendError(res, 'Unable to compute platform analytics', 500);
        }
    }
);

// --- SUPPORT TICKETS ---
router.get(
    '/tickets',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (_req, res) => {
        try {
            const snap = await db
                .collection('support_tickets')
                .orderBy('createdAt', 'desc')
                .get();
            res.status(200).json({
                success: true,
                tickets: snap.docs.map((d) => ({
                    id: d.id,
                    ...d.data(),
                    createdAt: toIso(d.data().createdAt),
                    updatedAt: toIso(d.data().updatedAt),
                })),
            });
        } catch (error) {
            console.error('List tickets error:', error);
            sendError(res, 'Unable to load support tickets', 500);
        }
    }
);

router.post(
    '/tickets',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const parsed = supportTicketSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid support ticket'
                );
                return;
            }
            const now = Timestamp.now();
            const docRef = db.collection('support_tickets').doc();
            const payload = {
                ...parsed.data,
                createdBy: (req as AuthenticatedRequest).user?.uid ?? '',
                createdAt: now,
                updatedAt: now,
            };
            await docRef.set(payload);

            res.status(201).json({
                success: true,
                ticket: {
                    id: docRef.id,
                    ...payload,
                    createdAt: now.toDate().toISOString(),
                    updatedAt: now.toDate().toISOString(),
                },
            });
        } catch (error) {
            console.error('Create ticket error:', error);
            sendError(res, 'Unable to create support ticket', 500);
        }
    }
);

router.patch(
    '/tickets/:id',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const id = paramId(req.params.id);
            const status = String(req.body?.status ?? '');
            const resolutionNote =
                req.body?.resolutionNote !== undefined
                    ? String(req.body.resolutionNote).trim()
                    : undefined;

            if (!['Open', 'In Progress', 'Resolved', 'Closed'].includes(status)) {
                sendError(res, 'Invalid ticket status');
                return;
            }
            const docRef = db.collection('support_tickets').doc(id);
            if (!(await docRef.get()).exists) {
                sendError(res, 'Ticket not found', 404);
                return;
            }
            const updatePayload: Record<string, unknown> = {
                status,
                updatedAt: Timestamp.now(),
            };
            if (resolutionNote !== undefined) {
                updatePayload.resolutionNote = resolutionNote;
            }
            await docRef.update(updatePayload);
            const refreshed = await docRef.get();
            res.status(200).json({
                success: true,
                ticket: {
                    id,
                    ...refreshed.data(),
                    createdAt: toIso(refreshed.data()?.createdAt),
                    updatedAt: toIso(refreshed.data()?.updatedAt),
                },
            });
        } catch (error) {
            console.error('Update ticket error:', error);
            sendError(res, 'Unable to update support ticket', 500);
        }
    }
);

router.delete(
    '/tickets/:id',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const docRef = db
                .collection('support_tickets')
                .doc(paramId(req.params.id));
            if (!(await docRef.get()).exists) {
                sendError(res, 'Ticket not found', 404);
                return;
            }
            await docRef.delete();
            res.status(200).json({ success: true });
        } catch (error) {
            console.error('Delete ticket error:', error);
            sendError(res, 'Unable to delete support ticket', 500);
        }
    }
);

// --- PLATFORM SETTINGS ---
router.get(
    '/settings',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (_req, res) => {
        try {
            const snap = await db
                .collection('platform_settings')
                .doc('general')
                .get();
            const d = snap.exists ? snap.data() ?? {} : {};
            res.status(200).json({
                success: true,
                settings: {
                    platformName: d.platformName ?? 'RamyaEdu',
                    supportEmail: d.supportEmail ?? 'support@ramyaedu.com',
                    supportPhone: d.supportPhone ?? '+91-9000000000',
                    defaultCurrency: d.defaultCurrency ?? 'INR',
                    defaultTrialDays: Number(d.defaultTrialDays ?? 14),
                    defaultGraceDays: Number(d.defaultGraceDays ?? 15),
                    maintenanceMode: Boolean(d.maintenanceMode ?? false),
                    allowNewRegistrations: Boolean(
                        d.allowNewRegistrations ?? true
                    ),
                },
            });
        } catch (error) {
            console.error('Get platform settings error:', error);
            sendError(res, 'Unable to load platform settings', 500);
        }
    }
);

router.put(
    '/settings',
    verifyFirebaseToken,
    requireRole('super_admin'),
    async (req, res) => {
        try {
            const parsed = platformSettingsSchema.safeParse(req.body);
            if (!parsed.success) {
                sendError(
                    res,
                    parsed.error.issues[0]?.message || 'Invalid platform settings'
                );
                return;
            }
            await db
                .collection('platform_settings')
                .doc('general')
                .set(
                    {
                        ...parsed.data,
                        updatedBy: (req as AuthenticatedRequest).user?.uid ?? '',
                        updatedAt: Timestamp.now(),
                    },
                    { merge: true }
                );
            res.status(200).json({ success: true, settings: parsed.data });
        } catch (error) {
            console.error('Save platform settings error:', error);
            sendError(res, 'Unable to save platform settings', 500);
        }
    }
);

export default router;
