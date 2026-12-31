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
        }).success,
        true
    );
});
