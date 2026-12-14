import test from 'node:test';
import assert from 'node:assert/strict';

import {
    normalizeAdmissionNo,
    studentPayloadSchema,
} from '../src/routes/students.routes.js';

test('studentPayloadSchema accepts valid student admission payload with defaults', () => {
    const parsed = studentPayloadSchema.safeParse({
        name: 'Aarav Sharma',
        admissionNo: 'RE-101',
        className: 'Class 10',
        section: 'A',
        phone: '9876543210',
    });

    assert.equal(parsed.success, true);
    if (parsed.success) {
        assert.equal(parsed.data.status, 'Active');
        assert.equal(parsed.data.admissionNo, 'RE-101');
    }
});

test('studentPayloadSchema rejects missing required fields and invalid email', () => {
    const invalid = studentPayloadSchema.safeParse({
        name: 'A',
        admissionNo: '',
        className: 'Class 1',
        section: 'A',
        phone: '123',
        email: 'not-an-email',
    });

    assert.equal(invalid.success, false);
});

test('normalizeAdmissionNo trims and lowercases for per-school duplicate checks', () => {
    assert.equal(normalizeAdmissionNo('  RE-001 '), 're-001');
});
