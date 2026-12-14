import test from 'node:test';
import assert from 'node:assert/strict';

import {
    schoolClassSchema,
    staffSchema,
    timetableSlotSchema,
} from '../src/routes/academics.routes.js';
import {
    attendanceBatchSchema,
    examinationSchema,
    feeInvoiceSchema,
    feePaymentSchema,
} from '../src/routes/operations.routes.js';
import {
    communicationSchema,
    libraryBookSchema,
    noticeSchema,
    transportRouteSchema,
} from '../src/routes/campus.routes.js';
import { schoolSettingsSchema } from '../src/routes/dashboard-and-settings.routes.js';

test('academics schemas validate staff, classes, and timetable slots cleanly', () => {
    assert.equal(
        staffSchema.safeParse({
            employeeId: 'EMP-10',
            name: 'Priya Sharma',
            roleCategory: 'Teacher',
            subjectOrDepartment: 'Mathematics',
            phone: '9876543210',
        }).success,
        true
    );

    assert.equal(
        schoolClassSchema.safeParse({
            className: 'Class 10',
            section: 'A',
            subjects: ['Math', 'Science'],
        }).success,
        true
    );

    assert.equal(
        timetableSlotSchema.safeParse({
            className: 'Class 10',
            section: 'A',
            dayOfWeek: 'Monday',
            periodNumber: 1,
            startTime: '08:00',
            endTime: '08:45',
            subject: 'Math',
            teacherName: 'Priya Sharma',
        }).success,
        true
    );
});

test('operations schemas validate attendance, fees, and exams', () => {
    assert.equal(
        attendanceBatchSchema.safeParse({
            date: '2026-12-14',
            className: 'Class 10',
            section: 'A',
            records: [
                {
                    studentId: 'stu-1',
                    studentName: 'Aarav',
                    admissionNo: 'RE-101',
                    status: 'Present',
                },
            ],
        }).success,
        true
    );

    assert.equal(
        feeInvoiceSchema.safeParse({
            studentName: 'Aarav',
            admissionNo: 'RE-101',
            feeTitle: 'Annual Tuition',
            amount: 12000,
            dueDate: '2026-12-31',
        }).success,
        true
    );

    assert.equal(
        feePaymentSchema.safeParse({ amountPaid: 5000, paymentMethod: 'UPI' })
            .success,
        true
    );

    assert.equal(
        examinationSchema.safeParse({
            examName: 'Mid Term',
            className: 'Class 10',
            subject: 'Science',
            examDate: '2026-12-20',
            maxMarks: 100,
            passingMarks: 33,
        }).success,
        true
    );
});

test('campus & settings schemas validate transport, library, notices, communication, settings', () => {
    assert.equal(
        transportRouteSchema.safeParse({
            routeName: 'Route 1 - North',
            vehicleNo: 'UP32-AB-1234',
            driverName: 'Ramesh Kumar',
            driverPhone: '9876500011',
            stops: 'Gate 1, Civil Lines, Main Square',
        }).success,
        true
    );

    assert.equal(
        libraryBookSchema.safeParse({
            title: 'Physics Fundamentals',
            author: 'H. C. Verma',
            category: 'Science',
            totalCopies: 5,
        }).success,
        true
    );

    assert.equal(
        noticeSchema.safeParse({
            title: 'Winter Vacation Notice',
            description: 'School remains closed from 25 Dec to 2 Jan.',
        }).success,
        true
    );

    assert.equal(
        communicationSchema.safeParse({
            recipientGroup: 'All Parents',
            channel: 'In-App',
            subject: 'PTM Schedule',
            message: 'Parent-teacher meeting on Saturday at 10 AM.',
        }).success,
        true
    );

    assert.equal(
        schoolSettingsSchema.safeParse({
            academicYear: '2026-2027',
            schoolTiming: '08:00 AM - 02:00 PM',
            attendanceMode: 'Daily',
            currencySymbol: '₹',
            receiptPrefix: 'RCPT-',
        }).success,
        true
    );
});
