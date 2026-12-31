import test from 'node:test';
import assert from 'node:assert/strict';

import {
    generateLicenseKey,
    licenseSchema,
    paymentSchema,
    platformSettingsSchema,
    subscriptionRenewSchema,
    subscriptionSchema,
    supportTicketSchema,
} from '../src/routes/super-admin.routes.js';
import { schoolStatusSchema } from '../src/routes/schools.routes.js';
import { computeSchoolAccessState } from '../src/utils/subscription-enforcement.js';

test('super-admin schemas validate subscriptions, licenses, and payments', () => {
    assert.equal(
        subscriptionSchema.safeParse({
            schoolId: 'SCH-001',
            schoolName: 'Sunrise Public School',
            planName: 'Annual Standard',
            amount: 14999,
            currency: 'INR',
            billingCycle: 'Annual',
            startDate: '2026-12-01',
            expiryDate: '2027-11-30',
            status: 'Active',
        }).success,
        true
    );

    assert.equal(
        licenseSchema.safeParse({
            schoolId: 'SCH-001',
            schoolName: 'Sunrise Public School',
            planName: 'Annual Standard',
            expiryDate: '2027-11-30',
            maxHosts: 2,
            status: 'Active',
        }).success,
        true
    );

    assert.equal(
        paymentSchema.safeParse({
            schoolId: 'SCH-001',
            schoolName: 'Sunrise Public School',
            planName: 'Annual Standard',
            amount: 14999,
            paymentMethod: 'Razorpay',
            status: 'Paid',
        }).success,
        true
    );
});

test('super-admin schemas validate tickets, platform settings, school status & key generator', () => {
    assert.equal(
        supportTicketSchema.safeParse({
            schoolId: 'SCH-001',
            schoolName: 'Sunrise Public School',
            subject: 'Google Drive reconnect help',
            description: 'Need guidance configuring OAuth test user.',
            category: 'Google Drive',
            priority: 'High',
        }).success,
        true
    );

    assert.equal(
        platformSettingsSchema.safeParse({
            platformName: 'RamyaEdu',
            supportEmail: 'support@ramyaedu.com',
            supportPhone: '+91-9876543210',
            defaultCurrency: 'INR',
            defaultTrialDays: 14,
            defaultGraceDays: 14,
            maintenanceMode: false,
            allowNewRegistrations: true,
        }).success,
        true
    );

    assert.equal(schoolStatusSchema.safeParse({ status: 'inactive' }).success, true);
    assert.equal(schoolStatusSchema.safeParse({ status: 'deleted' }).success, false);

    const key = generateLicenseKey('sch-01');
    assert.match(key, /^RAMYA-SCH01-\d{4}-[A-F0-9]{8}$/);

    // Invalid date or expiry before start must be rejected cleanly
    assert.equal(
        subscriptionSchema.safeParse({
            schoolId: 'SCH-001',
            schoolName: 'Sunrise Public School',
            planName: 'Annual Standard',
            amount: 14999,
            startDate: '2027-05-10',
            expiryDate: '2026-05-10',
            status: 'Active',
        }).success,
        false
    );

    assert.equal(
        subscriptionRenewSchema.safeParse({
            startDate: '2027-01-01',
            expiryDate: '2027-12-31',
            amount: 16000,
            billingCycle: 'Annual',
            gracePeriodDays: 21,
        }).success,
        true
    );
});

test('subscription enforcement enforces 15-day default, custom Read-Only grace days & auto full block', () => {
    const activeState = computeSchoolAccessState({
        schoolId: 'SCH-001',
        schoolStatus: 'active',
        subscriptions: [
            {
                id: 'sub-1',
                schoolId: 'SCH-001',
                planName: 'Annual Base',
                status: 'Active',
                startDate: '2026-01-01',
                expiryDate: '2026-12-31',
            },
        ],
        todayIso: '2026-12-31',
    });
    assert.equal(activeState.accessMode, 'active');

    // Day 10 after expiry -> within default 15-day Read-Only window
    const readOnlyState = computeSchoolAccessState({
        schoolId: 'SCH-001',
        schoolStatus: 'active',
        subscriptions: [
            {
                id: 'sub-1',
                schoolId: 'SCH-001',
                planName: 'Annual Base',
                status: 'Active',
                startDate: '2025-12-01',
                expiryDate: '2026-12-21',
            },
        ],
        todayIso: '2026-12-31',
    });
    assert.equal(readOnlyState.accessMode, 'read_only');
    assert.equal(readOnlyState.graceDaysTotal, 15);
    assert.equal(readOnlyState.graceDaysRemaining, 5);
    assert.equal(readOnlyState.subToMarkExpiredId, 'sub-1');
    assert.equal(readOnlyState.autoSuspendSchool, false);

    // Day 16 after expiry -> full automatic block + school suspension
    const blockedAfter15 = computeSchoolAccessState({
        schoolId: 'SCH-001',
        schoolStatus: 'active',
        subscriptions: [
            {
                id: 'sub-1',
                schoolId: 'SCH-001',
                planName: 'Annual Base',
                status: 'Active',
                startDate: '2025-12-01',
                expiryDate: '2026-12-15',
            },
        ],
        todayIso: '2026-12-31',
    });
    assert.equal(blockedAfter15.accessMode, 'blocked');
    assert.equal(blockedAfter15.reasonCode, 'SUBSCRIPTION_BLOCKED');
    assert.equal(blockedAfter15.autoSuspendSchool, true);

    // Custom 30-day grace override keeps same 16-day expired school in Read-Only!
    const customGraceState = computeSchoolAccessState({
        schoolId: 'SCH-001',
        schoolStatus: 'active',
        subscriptions: [
            {
                id: 'sub-1',
                schoolId: 'SCH-001',
                planName: 'Custom Plan',
                status: 'Expired',
                startDate: '2025-12-01',
                expiryDate: '2026-12-15',
                gracePeriodDays: 30,
            },
        ],
        todayIso: '2026-12-31',
    });
    assert.equal(customGraceState.accessMode, 'read_only');
    assert.equal(customGraceState.graceDaysTotal, 30);
    assert.equal(customGraceState.graceDaysRemaining, 14);

    // Unassigned school past default 14d trial + 15d grace -> auto full block
    const unassignedBlocked = computeSchoolAccessState({
        schoolId: 'SCH-NEW',
        schoolStatus: 'active',
        schoolCreatedAt: '2026-11-01',
        subscriptions: [],
        platformPolicy: { defaultTrialDays: 14, defaultGraceDays: 15 },
        todayIso: '2026-12-31',
    });
    assert.equal(unassignedBlocked.accessMode, 'blocked');
    assert.equal(unassignedBlocked.reasonCode, 'SUBSCRIPTION_REQUIRED');
    assert.equal(unassignedBlocked.autoSuspendSchool, true);
});
