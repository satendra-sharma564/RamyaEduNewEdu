import test from 'node:test';
import assert from 'node:assert/strict';

import { provisionStudentLoginSchema } from '../src/routes/students.routes.js';
import { matchesStudentRecord } from '../src/routes/student-portal.routes.js';

test('provisionStudentLoginSchema validates student credentials cleanly', () => {
    assert.equal(
        provisionStudentLoginSchema.safeParse({
            email: 'aarav.student@school.com',
            password: 'Password@123',
        }).success,
        true
    );

    assert.equal(
        provisionStudentLoginSchema.safeParse({
            email: 'bad-email',
            password: '123',
        }).success,
        false
    );
});

test('matchesStudentRecord isolates attendance, fees, and exam results accurately', () => {
    assert.equal(
        matchesStudentRecord(
            { studentId: 'stu-1', admissionNo: 'RE-101', studentName: 'Aarav' },
            'stu-1',
            'RE-101',
            'Aarav'
        ),
        true
    );
    assert.equal(
        matchesStudentRecord(
            { admissionNo: ' re-101 ', studentName: 'Other' },
            'stu-9',
            'RE-101',
            'Aarav'
        ),
        true
    );
    assert.equal(
        matchesStudentRecord(
            { studentId: 'stu-2', admissionNo: 'RE-102', studentName: 'Aarav' },
            'stu-1',
            'RE-101',
            'Aarav'
        ),
        false
    );
});
