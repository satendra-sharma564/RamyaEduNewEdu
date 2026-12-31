import type { NextFunction, Response } from 'express';
import { Timestamp } from 'firebase-admin/firestore';

import { db } from '../config/firebase.js';
import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';

export type AccessMode = 'active' | 'read_only' | 'blocked';

export interface SubscriptionAccessState {
    accessMode: AccessMode;
    reasonCode: string;
    message: string;
    planName: string;
    subscriptionId: string;
    subscriptionStatus: string;
    expiryDate: string;
    readOnlyEndsOn: string;
    graceDaysTotal: number;
    graceDaysRemaining: number;
    subToMarkExpiredId: string | null;
    autoSuspendSchool: boolean;
}

export interface RawSubscriptionRecord {
    id: string;
    schoolId?: unknown;
    planName?: unknown;
    status?: unknown;
    startDate?: unknown;
    expiryDate?: unknown;
    gracePeriodDays?: unknown;
    updatedAt?: unknown;
}

export interface RawPlatformPolicy {
    defaultTrialDays?: number;
    defaultGraceDays?: number;
}

const ISO_DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const MUTATION_METHODS = new Set(['POST', 'PUT', 'PATCH', 'DELETE']);

export function getLocalIsoDateIst(now = new Date()): string {
    // Use Asia/Kolkata calendar date so midnight transitions match Indian school days.
    const ist = new Date(now.getTime() + 330 * 60 * 1000);
    const y = ist.getUTCFullYear();
    const m = String(ist.getUTCMonth() + 1).padStart(2, '0');
    const d = String(ist.getUTCDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
}

export function addDaysIso(baseIso: string, days: number): string {
    const parsed = Date.parse(`${baseIso}T00:00:00.000Z`);
    if (Number.isNaN(parsed)) return baseIso;
    const dt = new Date(parsed + days * 86400000);
    return dt.toISOString().slice(0, 10);
}

export function diffIsoDays(fromIso: string, toIso: string): number {
    const a = Date.parse(`${fromIso}T00:00:00.000Z`);
    const b = Date.parse(`${toIso}T00:00:00.000Z`);
    if (Number.isNaN(a) || Number.isNaN(b)) return 0;
    return Math.round((b - a) / 86400000);
}

function toIsoDate(value: unknown): string {
    if (typeof value === 'string') {
        const trimmed = value.trim();
        if (ISO_DATE_RE.test(trimmed)) return trimmed;
        const ms = Date.parse(trimmed);
        if (!Number.isNaN(ms)) return new Date(ms).toISOString().slice(0, 10);
    }
    if (value && typeof value === 'object') {
        const maybeTs = value as {
            toDate?: () => Date;
            _seconds?: number;
            seconds?: number;
        };
        if (typeof maybeTs.toDate === 'function') {
            return maybeTs.toDate().toISOString().slice(0, 10);
        }
        const secs = maybeTs._seconds ?? maybeTs.seconds;
        if (typeof secs === 'number') {
            return new Date(secs * 1000).toISOString().slice(0, 10);
        }
    }
    return '';
}

function normalizeGraceDays(raw: unknown, fallback = 15): number {
    if (raw === null || raw === undefined || raw === '') return fallback;
    const num = Number(raw);
    if (!Number.isFinite(num)) return fallback;
    return Math.max(0, Math.min(365, Math.floor(num)));
}

/**
 * Computes whether a school has Full Access, Read-Only Grace Access (default 15 days / custom),
 * or Automatic Full Block when subscription is missing or expired past the grace window.
 */
export function computeSchoolAccessState(params: {
    schoolId: string;
    schoolStatus: string;
    schoolCreatedAt?: unknown;
    subscriptions: RawSubscriptionRecord[];
    platformPolicy?: RawPlatformPolicy;
    todayIso?: string;
}): SubscriptionAccessState {
    const todayIso = params.todayIso ?? getLocalIsoDateIst();
    const defaultGrace = normalizeGraceDays(
        params.platformPolicy?.defaultGraceDays,
        15
    );
    const defaultTrial = normalizeGraceDays(
        params.platformPolicy?.defaultTrialDays,
        14
    );

    if (params.schoolStatus.trim().toLowerCase() === 'inactive') {
        return {
            accessMode: 'blocked',
            reasonCode: 'SCHOOL_SUSPENDED',
            message:
                'Your school portal is suspended due to an inactive or expired subscription. Contact Super Admin to renew and restore access.',
            planName: '',
            subscriptionId: '',
            subscriptionStatus: 'Suspended',
            expiryDate: '',
            readOnlyEndsOn: '',
            graceDaysTotal: defaultGrace,
            graceDaysRemaining: 0,
            subToMarkExpiredId: null,
            autoSuspendSchool: false,
        };
    }

    const matching = params.subscriptions.filter(
        (s) =>
            String(s.schoolId ?? '').trim().toLowerCase() ===
            params.schoolId.trim().toLowerCase()
    );

    // 1) Any Active or Trial subscription still within its term grants full access.
    const validSub = matching.find((s) => {
        const st = String(s.status ?? '');
        const exp = toIsoDate(s.expiryDate);
        return (st === 'Active' || st === 'Trial') && exp && exp >= todayIso;
    });

    if (validSub) {
        const exp = toIsoDate(validSub.expiryDate);
        const graceDays = normalizeGraceDays(
            validSub.gracePeriodDays,
            defaultGrace
        );
        return {
            accessMode: 'active',
            reasonCode: 'ACTIVE',
            message: 'Subscription is active.',
            planName: String(validSub.planName ?? 'Active Plan'),
            subscriptionId: validSub.id,
            subscriptionStatus: String(validSub.status ?? 'Active'),
            expiryDate: exp,
            readOnlyEndsOn: addDaysIso(exp, graceDays),
            graceDaysTotal: graceDays,
            graceDaysRemaining: graceDays,
            subToMarkExpiredId: null,
            autoSuspendSchool: false,
        };
    }

    // 2) Inspect the most recent subscription (if one exists).
    if (matching.length > 0) {
        const sorted = [...matching].sort((a, b) => {
            const expA = toIsoDate(a.expiryDate);
            const expB = toIsoDate(b.expiryDate);
            if (expA !== expB) return expB.localeCompare(expA);
            return String(b.id).localeCompare(String(a.id));
        });
        const latest = sorted[0];
        const status = String(latest.status ?? 'Expired');
        const exp = toIsoDate(latest.expiryDate) || todayIso;
        const planName = String(latest.planName ?? 'Subscription');
        const graceDays = normalizeGraceDays(
            latest.gracePeriodDays,
            defaultGrace
        );

        if (status === 'Cancelled') {
            return {
                accessMode: 'blocked',
                reasonCode: 'SUBSCRIPTION_CANCELLED',
                message:
                    'School subscription has been cancelled. Contact Super Admin to reactivate or assign a new plan.',
                planName,
                subscriptionId: latest.id,
                subscriptionStatus: 'Cancelled',
                expiryDate: exp,
                readOnlyEndsOn: exp,
                graceDaysTotal: graceDays,
                graceDaysRemaining: 0,
                subToMarkExpiredId: null,
                autoSuspendSchool: true,
            };
        }

        const effectiveAnchor =
            status === 'Expired' && exp > todayIso ? todayIso : exp;
        const readOnlyEndsOn = addDaysIso(effectiveAnchor, graceDays);
        const daysRemaining = diffIsoDays(todayIso, readOnlyEndsOn);
        const needsExpiredSync =
            (status === 'Active' || status === 'Trial') && exp < todayIso;

        if (daysRemaining >= 0) {
            return {
                accessMode: 'read_only',
                reasonCode: 'SUBSCRIPTION_READ_ONLY',
                message: `Subscription (${planName}) expired on ${effectiveAnchor}. Portal is in Read-Only mode (${daysRemaining} day(s) left before automatic full block). You can view/export data; renewals unlock editing.`,
                planName,
                subscriptionId: latest.id,
                subscriptionStatus: 'Expired',
                expiryDate: effectiveAnchor,
                readOnlyEndsOn,
                graceDaysTotal: graceDays,
                graceDaysRemaining: daysRemaining,
                subToMarkExpiredId: needsExpiredSync ? latest.id : null,
                autoSuspendSchool: false,
            };
        }

        return {
            accessMode: 'blocked',
            reasonCode: 'SUBSCRIPTION_BLOCKED',
            message: `Subscription (${planName}) and its ${graceDays}-day Read-Only grace window ended on ${readOnlyEndsOn}. Portal is automatically blocked until a new subscription is activated.`,
            planName,
            subscriptionId: latest.id,
            subscriptionStatus: 'Expired',
            expiryDate: effectiveAnchor,
            readOnlyEndsOn,
            graceDaysTotal: graceDays,
            graceDaysRemaining: 0,
            subToMarkExpiredId: needsExpiredSync ? latest.id : null,
            autoSuspendSchool: true,
        };
    }

    // 3) No subscription record assigned yet: use school creation date + defaultTrial + defaultGrace.
    const createdIso = toIsoDate(params.schoolCreatedAt) || todayIso;
    const trialEndsOn = addDaysIso(createdIso, defaultTrial);
    const readOnlyEndsOn = addDaysIso(trialEndsOn, defaultGrace);

    if (todayIso <= trialEndsOn) {
        return {
            accessMode: 'active',
            reasonCode: 'DEFAULT_TRIAL',
            message: `Free onboarding trial active until ${trialEndsOn}.`,
            planName: 'Onboarding Trial',
            subscriptionId: '',
            subscriptionStatus: 'Trial',
            expiryDate: trialEndsOn,
            readOnlyEndsOn,
            graceDaysTotal: defaultGrace,
            graceDaysRemaining: defaultGrace,
            subToMarkExpiredId: null,
            autoSuspendSchool: false,
        };
    }

    const daysRemaining = diffIsoDays(todayIso, readOnlyEndsOn);
    if (daysRemaining >= 0) {
        return {
            accessMode: 'read_only',
            reasonCode: 'SUBSCRIPTION_READ_ONLY',
            message: `No active subscription found after trial ended on ${trialEndsOn}. Portal is in Read-Only mode (${daysRemaining} day(s) left before full block). Subscribe via Super Admin to restore full access.`,
            planName: 'Trial Expired',
            subscriptionId: '',
            subscriptionStatus: 'Expired',
            expiryDate: trialEndsOn,
            readOnlyEndsOn,
            graceDaysTotal: defaultGrace,
            graceDaysRemaining: daysRemaining,
            subToMarkExpiredId: null,
            autoSuspendSchool: false,
        };
    }

    return {
        accessMode: 'blocked',
        reasonCode: 'SUBSCRIPTION_REQUIRED',
        message: `Trial and ${defaultGrace}-day Read-Only window ended on ${readOnlyEndsOn} without a subscription. Portal is automatically blocked until Super Admin assigns a subscription.`,
        planName: 'Unassigned',
        subscriptionId: '',
        subscriptionStatus: 'Expired',
        expiryDate: trialEndsOn,
        readOnlyEndsOn,
        graceDaysTotal: defaultGrace,
        graceDaysRemaining: 0,
        subToMarkExpiredId: null,
        autoSuspendSchool: true,
    };
}

export async function evaluateAndSyncSchoolAccess(
    schoolId: string
): Promise<SubscriptionAccessState> {
    const cleanId = schoolId.trim();
    const [schoolSnap, settingsSnap, subsSnap] = await Promise.all([
        db.collection('schools').doc(cleanId).get(),
        db.collection('platform_settings').doc('general').get(),
        db.collection('subscriptions').get(),
    ]);

    if (!schoolSnap.exists) {
        return {
            accessMode: 'blocked',
            reasonCode: 'SCHOOL_NOT_FOUND',
            message: 'School account is unavailable.',
            planName: '',
            subscriptionId: '',
            subscriptionStatus: 'Suspended',
            expiryDate: '',
            readOnlyEndsOn: '',
            graceDaysTotal: 15,
            graceDaysRemaining: 0,
            subToMarkExpiredId: null,
            autoSuspendSchool: false,
        };
    }

    const sd = schoolSnap.data() ?? {};
    const schoolCode = String(sd.schoolCode ?? cleanId).trim();
    const policy = settingsSnap.exists ? settingsSnap.data() ?? {} : {};

    const subscriptions: RawSubscriptionRecord[] = subsSnap.docs
        .map((d): RawSubscriptionRecord => ({
            id: d.id,
            ...(d.data() as Record<string, unknown>),
        }))
        .filter((s) => {
            const sid = String(s.schoolId ?? '').trim().toLowerCase();
            return (
                sid === cleanId.toLowerCase() ||
                sid === schoolCode.toLowerCase()
            );
        });

    const state = computeSchoolAccessState({
        schoolId: cleanId,
        schoolStatus: String(sd.status ?? 'active'),
        schoolCreatedAt: sd.createdAt,
        subscriptions: subscriptions.map((s) => ({
            ...s,
            schoolId: cleanId,
        })),
        platformPolicy: {
            defaultTrialDays: Number(policy.defaultTrialDays ?? 14),
            defaultGraceDays: Number(policy.defaultGraceDays ?? 15),
        },
    });

    const writes: Promise<unknown>[] = [];
    if (state.subToMarkExpiredId) {
        writes.push(
            db.collection('subscriptions').doc(state.subToMarkExpiredId).update({
                status: 'Expired',
                updatedAt: Timestamp.now(),
            })
        );
    }
    if (
        state.autoSuspendSchool &&
        String(sd.status ?? 'active').toLowerCase() === 'active'
    ) {
        writes.push(
            db.collection('schools').doc(cleanId).update({
                status: 'inactive',
                autoSuspendedReason: state.reasonCode,
                autoSuspendedAt: Timestamp.now(),
                updatedAt: Timestamp.now(),
            })
        );
    }
    if (writes.length > 0) {
        await Promise.all(writes);
    }

    return state;
}

export async function enforceSchoolSubscriptionForRequest(
    schoolId: string,
    req: AuthenticatedRequest,
    res: Response
): Promise<boolean> {
    const state = await evaluateAndSyncSchoolAccess(schoolId);

    if (state.accessMode === 'blocked') {
        res.status(403).json({
            success: false,
            code: state.reasonCode,
            accessMode: 'blocked',
            message: state.message,
            subscriptionAccess: state,
        });
        return false;
    }

    if (
        state.accessMode === 'read_only' &&
        MUTATION_METHODS.has(req.method.toUpperCase())
    ) {
        res.status(402).json({
            success: false,
            code: 'SUBSCRIPTION_READ_ONLY',
            accessMode: 'read_only',
            message: state.message,
            subscriptionAccess: state,
        });
        return false;
    }

    return true;
}

export async function resolveUserSchoolId(uid: string): Promise<string | null> {
    const userSnap = await db.collection('users').doc(uid).get();
    if (!userSnap.exists) return null;
    const schoolId = userSnap.data()?.schoolId;
    return typeof schoolId === 'string' && schoolId.trim()
        ? schoolId.trim()
        : null;
}

/**
 * Route-level guard for routers that resolve school ownership inline (e.g. Google Drive / Students).
 */
export async function requireActiveSubscriptionGuard(
    req: AuthenticatedRequest,
    res: Response,
    next: NextFunction
): Promise<void> {
    const uid = req.user?.uid;
    const role = req.user?.role;
    if (!uid || !role || role === 'super_admin') {
        next();
        return;
    }

    const schoolId = await resolveUserSchoolId(uid);
    if (!schoolId) {
        next();
        return;
    }

    const allowed = await enforceSchoolSubscriptionForRequest(schoolId, req, res);
    if (allowed) {
        next();
    }
}

export async function reactivateSchoolOnSubscriptionGrant(
    schoolIdOrCode: string
): Promise<void> {
    const raw = schoolIdOrCode.trim();
    if (!raw) return;

    const byId = await db.collection('schools').doc(raw).get();
    let targetRef = byId.exists ? byId.ref : null;
    if (!targetRef) {
        const byCode = await db
            .collection('schools')
            .where('schoolCode', '==', raw.toUpperCase())
            .limit(1)
            .get();
        if (!byCode.empty) {
            targetRef = byCode.docs[0].ref;
        }
    }

    if (!targetRef) return;
    const snap = await targetRef.get();
    if (String(snap.data()?.status ?? 'active').toLowerCase() !== 'active') {
        await targetRef.update({
            status: 'active',
            autoSuspendedReason: null,
            updatedAt: Timestamp.now(),
        });
    }
}
