import test from 'node:test';
import assert from 'node:assert/strict';

import { provisionParentLoginSchema } from '../src/routes/students.routes.js';
import { resolveSelectedChild } from '../src/routes/parent-portal.routes.js';

test('provisionParentLoginSchema validates parent login credentials cleanly', () => {
    assert.equal(
        provisionParentLoginSchema.safeParse({
            parentName: 'Rajesh Sharma',
            email: 'rajesh.parent@gmail.com',
            password: 'Password@123',
        }).success,
        true
    );

    assert.equal(
        provisionParentLoginSchema.safeParse({
            email: 'bad-email',
            password: '123',
        }).success,
        false
    );
});

test('resolveSelectedChild enforces parent child ownership strictly', () => {
    const children = [
        {
            studentId: 'stu-1',
            name: 'Aarav',
            admissionNo: 'RE-101',
            className: 'Class 8',
            section: 'A',
        },
        {
            studentId: 'stu-2',
            name: 'Ananya',
            admissionNo: 'RE-102',
            className: 'Class 5',
            section: 'B',
        },
    ];

    assert.equal(resolveSelectedChild(children)?.studentId, 'stu-1');
    assert.equal(resolveSelectedChild(children, 'stu-2')?.name, 'Ananya');
    assert.equal(resolveSelectedChild(children, 'stu-other'), null);
});
