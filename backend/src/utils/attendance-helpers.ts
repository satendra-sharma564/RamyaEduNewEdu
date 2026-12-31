import type {
    CollectionReference,
    Query,
} from 'firebase-admin/firestore';

import type { AuthenticatedRequest } from '../middleware/auth.middleware.js';

export interface SerializedAttendanceRecord {
    studentId: string;
    studentName: string;
    admissionNo: string;
    status: 'Present' | 'Absent' | 'Late' | string;
}

export interface SerializedAttendanceSheet {
    id: string;
    date: string;
    className: string;
    section: string;
    records: SerializedAttendanceRecord[];
    schoolId: string;
    markedByUid: string;
    markedByName: string;
    markedByRole: 'teacher' | 'school_admin' | string;
    updatedAt: string | null;
    presentCount: number;
    absentCount: number;
    lateCount: number;
    totalCount: number;
}

export interface AttendanceQueryFilters {
    date?: string;
    startDate?: string;
    endDate?: string;
    className?: string;
    section?: string;
    limit?: number;
}

const ISO_DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

export function buildAttendanceSheetKey(
    date: string,
    className: string,
    section: string
): string {
    return `${date}_${className}_${section}`
        .toLowerCase()
        .replace(/[^a-z0-9_-]/g, '_');
}

function toIsoTimestamp(value: unknown): string | null {
    if (!value) return null;
    if (typeof value === 'string') return value;
    if (typeof value === 'object' && value !== null) {
        const maybeTimestamp = value as {
            toDate?: () => Date;
            _seconds?: number;
            seconds?: number;
        };
        if (typeof maybeTimestamp.toDate === 'function') {
            return maybeTimestamp.toDate().toISOString();
        }
        const secs = maybeTimestamp._seconds ?? maybeTimestamp.seconds;
        if (typeof secs === 'number') {
            return new Date(secs * 1000).toISOString();
        }
    }
    return null;
}

export function serializeAttendanceDoc(
    id: string,
    raw: Record<string, unknown>
): SerializedAttendanceSheet {
    const recordsRaw = Array.isArray(raw.records) ? raw.records : [];
    const records: SerializedAttendanceRecord[] = recordsRaw
        .filter((item): item is Record<string, unknown> =>
            Boolean(item && typeof item === 'object')
        )
        .map((item) => ({
            studentId: String(item.studentId ?? ''),
            studentName: String(item.studentName ?? ''),
            admissionNo: String(item.admissionNo ?? ''),
            status: String(item.status ?? 'Present'),
        }));

    let presentCount = 0;
    let absentCount = 0;
    let lateCount = 0;
    for (const r of records) {
        if (r.status === 'Absent') absentCount++;
        else if (r.status === 'Late') lateCount++;
        else presentCount++;
    }

    const markedByUid = String(
        raw.markedByUid ?? raw.updatedBy ?? ''
    ).trim();
    const rawRole = String(raw.markedByRole ?? '').trim();
    const markedByName = String(raw.markedByName ?? '').trim();
    const inferredRole =
        rawRole ||
        (markedByName && !markedByName.startsWith('School Admin')
            ? 'teacher'
            : 'school_admin');

    return {
        id,
        date: String(raw.date ?? ''),
        className: String(raw.className ?? ''),
        section: String(raw.section ?? ''),
        records,
        schoolId: String(raw.schoolId ?? ''),
        markedByUid,
        markedByName:
            markedByName ||
            (inferredRole === 'teacher' ? 'Teacher' : 'School Admin'),
        markedByRole: inferredRole,
        updatedAt: toIsoTimestamp(raw.updatedAt),
        presentCount,
        absentCount,
        lateCount,
        totalCount: records.length,
    };
}

/**
 * Normalizes and deduplicates attendance documents so legacy mixed-case keys
 * (e.g. `2026-12-31_Nursery_A` vs `2026-12-31_nursery_a`) collapse to the latest save.
 */
export function dedupeAndSerializeSheets(
    entries: Array<{ id: string; data: Record<string, unknown> }>
): SerializedAttendanceSheet[] {
    const byCanonical = new Map<string, SerializedAttendanceSheet>();

    for (const entry of entries) {
        const sheet = serializeAttendanceDoc(entry.id, entry.data);
        const key = buildAttendanceSheetKey(
            sheet.date,
            sheet.className,
            sheet.section
        );
        const existing = byCanonical.get(key);
        if (!existing) {
            byCanonical.set(key, sheet);
            continue;
        }
        const existingMs = existing.updatedAt
            ? Date.parse(existing.updatedAt) || 0
            : 0;
        const nextMs = sheet.updatedAt ? Date.parse(sheet.updatedAt) || 0 : 0;
        const prefersTeacher =
            nextMs === existingMs && sheet.markedByRole === 'teacher';
        if (nextMs > existingMs || prefersTeacher) {
            byCanonical.set(key, sheet);
        }
    }

    return Array.from(byCanonical.values()).sort((a, b) => {
        const dateCmp = b.date.localeCompare(a.date);
        if (dateCmp !== 0) return dateCmp;
        const clsCmp = a.className.localeCompare(b.className);
        if (clsCmp !== 0) return clsCmp;
        return a.section.localeCompare(b.section);
    });
}

export async function queryAttendanceSheets(
    attendanceCollection: CollectionReference,
    filters: AttendanceQueryFilters
): Promise<SerializedAttendanceSheet[]> {
    const date = (filters.date ?? '').trim();
    const startDate = (filters.startDate ?? '').trim();
    const endDate = (filters.endDate ?? '').trim();
    const className = (filters.className ?? '').trim();
    const section = (filters.section ?? '').trim();
    const limit = filters.limit ?? 90;

    let q: Query;
    if (ISO_DATE_RE.test(date)) {
        q = attendanceCollection.where('date', '==', date);
    } else if (ISO_DATE_RE.test(startDate) || ISO_DATE_RE.test(endDate)) {
        q = attendanceCollection.orderBy('date', 'desc');
        if (ISO_DATE_RE.test(startDate)) {
            q = q.where('date', '>=', startDate);
        }
        if (ISO_DATE_RE.test(endDate)) {
            q = q.where('date', '<=', endDate);
        }
        q = q.limit(limit);
    } else {
        q = attendanceCollection.orderBy('date', 'desc').limit(limit);
    }

    const snap = await q.get();
    const sheets = dedupeAndSerializeSheets(
        snap.docs.map((d) => ({
            id: d.id,
            data: d.data() as Record<string, unknown>,
        }))
    );

    return sheets.filter((sheet) => {
        if (
            className &&
            className.toLowerCase() !== 'all' &&
            sheet.className.trim().toLowerCase() !== className.toLowerCase()
        ) {
            return false;
        }
        if (
            section &&
            section.toLowerCase() !== 'all' &&
            sheet.section.trim().toLowerCase() !== section.toLowerCase()
        ) {
            return false;
        }
        return true;
    });
}

function csvCell(value: unknown): string {
    const raw = String(value ?? '');
    const safe = /^[=+\-@\t\r]/.test(raw) ? `'${raw}` : raw;
    return `"${safe.replace(/"/g, '""')}"`;
}

export function buildAttendanceCsv(
    sheets: SerializedAttendanceSheet[]
): string {
    const lines: string[] = [
        [
            'Date',
            'Class',
            'Section',
            'Admission No',
            'Student Name',
            'Status',
            'Marked By',
            'Marked Role',
            'Updated At',
        ]
            .map(csvCell)
            .join(','),
    ];

    for (const sheet of sheets) {
        const roleLabel =
            sheet.markedByRole === 'teacher' ? 'Teacher' : 'School Admin';
        for (const rec of sheet.records) {
            lines.push(
                [
                    sheet.date,
                    sheet.className,
                    sheet.section,
                    rec.admissionNo,
                    rec.studentName,
                    rec.status,
                    sheet.markedByName,
                    roleLabel,
                    sheet.updatedAt ?? '',
                ]
                    .map(csvCell)
                    .join(',')
            );
        }
    }

    // Prefix UTF-8 BOM so Excel opens Unicode & characters cleanly.
    return `\uFEFF${lines.join('\r\n')}`;
}

export function resolveAdminDisplayName(
    req: AuthenticatedRequest,
    fallback = 'School Admin'
): string {
    const email = String(req.user?.email ?? '').trim();
    return email ? `${fallback} (${email})` : fallback;
}
