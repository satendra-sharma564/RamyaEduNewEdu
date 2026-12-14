import test from 'node:test';
import assert from 'node:assert/strict';

import {
    computeFeePaymentResult,
    isStaffVisibleNotice,
    staffLibraryCirculationSchema,
    staffTransportStatusSchema,
} from '../src/routes/staff-portal.routes.js';
import { noticeSchema } from '../src/routes/campus.routes.js';

test('staffTransportStatusSchema accepts only Active or Maintenance', () => {
    assert.equal(
        staffTransportStatusSchema.safeParse({ status: 'Active' }).success,
        true
    );
    assert.equal(
        staffTransportStatusSchema.safeParse({ status: 'Maintenance' }).success,
        true
    );
    assert.equal(
        staffTransportStatusSchema.safeParse({ status: 'Retired' }).success,
        false
    );
});

test('staffLibraryCirculationSchema enforces valid issue/return actions', () => {
    assert.equal(
        staffLibraryCirculationSchema.safeParse({
            action: 'issue',
            borrower: 'Riya Verma',
        }).success,
        true
    );
    assert.equal(
        staffLibraryCirculationSchema.safeParse({ action: 'return' }).success,
        true
    );
    assert.equal(
        staffLibraryCirculationSchema.safeParse({ action: 'delete' }).success,
        false
    );
});

test('computeFeePaymentResult caps paidAmount cleanly and resolves status', () => {
    const partial = computeFeePaymentResult(5000, 0, 2000, 'RCPT-101');
    assert.equal(partial.nextPaid, 2000);
    assert.equal(partial.status, 'Partial');
    assert.equal(partial.receiptNo, 'RCPT-101');

    const full = computeFeePaymentResult(5000, 2000, 4000, '');
    assert.equal(full.nextPaid, 5000);
    assert.equal(full.status, 'Paid');
    assert.ok(full.receiptNo.startsWith('RCPT-'));
});

test('isStaffVisibleNotice filters notices for All and Staff audiences', () => {
    assert.equal(isStaffVisibleNotice('All'), true);
    assert.equal(isStaffVisibleNotice('Staff'), true);
    assert.equal(isStaffVisibleNotice('Teachers'), false);
    assert.equal(isStaffVisibleNotice('Students'), false);
    assert.equal(
        noticeSchema.safeParse({
            title: 'Office Timing Update',
            description: 'Non-teaching staff desk opens at 8 AM.',
            audience: 'Staff',
            priority: 'Important',
        }).success,
        true
    );
});
