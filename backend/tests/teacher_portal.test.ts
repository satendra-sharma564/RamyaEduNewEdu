import test from 'node:test';
import assert from 'node:assert/strict';

import {
    provisionStaffLoginSchema,
    staffSchema,
} from '../src/routes/academics.routes.js';

test('staffSchema and provisionStaffLoginSchema validate teacher login provisioning cleanly', () => {
    assert.equal(
        staffSchema.safeParse({
            employeeId: 'TCH-101',
            name: 'Anita Verma',
            roleCategory: 'Teacher',
            subjectOrDepartment: 'Science',
            phone: '9876543210',
            email: 'anita@school.com',
            createLogin: true,
            password: 'Password@123',
        }).success,
        true
    );

    assert.equal(
        provisionStaffLoginSchema.safeParse({
            email: 'anita@school.com',
            password: 'Password@123',
        }).success,
        true
    );

    assert.equal(
        provisionStaffLoginSchema.safeParse({
            email: 'invalid-email',
            password: '123',
        }).success,
        false
    );
});
