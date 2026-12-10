
import { useEffect, useMemo, useState, type FormEvent } from 'react';
import { auth } from '../firebase';

interface School {
    id: string;
    name: string;
    schoolCode: string;
    email: string;
    phone: string;
    address: string;
    principalName?: string;
    website?: string;
    adminName?: string;
    adminEmail?: string;
    adminPhone?: string;
    status: 'active' | 'inactive';
}

const initialForm = {
    name: '',
    schoolCode: '',
    email: '',
    phone: '',
    address: '',
    principalName: '',
    website: '',
    adminName: '',
    adminEmail: '',
    adminPhone: '',
    adminPassword: '',
};

export default function SchoolManagement() {
    const [schools, setSchools] = useState<School[]>([]);
    const [search, setSearch] = useState('');
    const [loading, setLoading] = useState(true);
    const [saving, setSaving] = useState(false);
    const [error, setError] = useState('');
    const [success, setSuccess] = useState('');
    const [showForm, setShowForm] = useState(false);

    const [logoPreview, setLogoPreview] = useState('');
    const [bannerPreview, setBannerPreview] = useState('');

    const [form, setForm] = useState(initialForm);

    const API_URL =
        import.meta.env.VITE_API_BASE_URL || 'http://localhost:5000';

    const fetchSchools = async () => {
        try {
            setLoading(true);
            setError('');

            const user = auth.currentUser;

            if (!user) {
                throw new Error('Please login again to continue.');
            }

            const token = await user.getIdToken();

            const response = await fetch(`${API_URL}/api/schools`, {
                headers: {
                    Authorization: `Bearer ${token}`,
                },
            });

            const result = await response.json();

            if (!response.ok || !result.success) {
                throw new Error(result.message || 'Unable to fetch schools.');
            }

            setSchools(result.schools || []);
        } catch (err) {
            setError(
                err instanceof Error ? err.message : 'Something went wrong.'
            );
        } finally {
            setLoading(false);
        }
    };

    useEffect(() => {
        void fetchSchools();
    }, []);

    const filteredSchools = useMemo(() => {
        const query = search.trim().toLowerCase();

        if (!query) return schools;

        return schools.filter((school) =>
            [
                school.name,
                school.schoolCode,
                school.email,
                school.phone,
                school.adminName,
                school.adminEmail,
                school.adminPhone,
            ].some((value) => value?.toLowerCase().includes(query))
        );
    }, [schools, search]);

    const updateField = (field: string, value: string) => {
        setForm((previous) => ({
            ...previous,
            [field]: value,
        }));
    };

    const handleImage = (
        file: File | undefined,
        type: 'logo' | 'banner'
    ) => {
        if (!file) return;

        const allowedTypes = ['image/png', 'image/jpeg', 'image/webp'];

        if (!allowedTypes.includes(file.type)) {
            alert('Only PNG, JPG and WEBP images are allowed.');
            return;
        }

        if (file.size > 5 * 1024 * 1024) {
            alert('Image size must not exceed 5 MB.');
            return;
        }

        const preview = URL.createObjectURL(file);

        if (type === 'logo') {
            setLogoPreview((previous) => {
                if (previous) URL.revokeObjectURL(previous);
                return preview;
            });
        } else {
            setBannerPreview((previous) => {
                if (previous) URL.revokeObjectURL(previous);
                return preview;
            });
        }
    };

    const resetForm = () => {
        setForm(initialForm);

        if (logoPreview) URL.revokeObjectURL(logoPreview);
        if (bannerPreview) URL.revokeObjectURL(bannerPreview);

        setLogoPreview('');
        setBannerPreview('');
        setShowForm(false);
        setError('');
        setSuccess('');
    };

    const handleSave = async (event: FormEvent<HTMLFormElement>) => {
        event.preventDefault();

        try {
            setSaving(true);
            setError('');
            setSuccess('');

            const user = auth.currentUser;

            if (!user) {
                throw new Error('Please login again to continue.');
            }

            const token = await user.getIdToken();

            const response = await fetch(`${API_URL}/api/schools`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                    Authorization: `Bearer ${token}`,
                },
                body: JSON.stringify(form),
            });

            const result = await response.json();

            if (!response.ok || !result.success) {
                throw new Error(result.message || 'Unable to create school.');
            }

            setSuccess(
                `School and School Admin created successfully. Admin Email: ${result.adminEmail}`
            );

            setForm(initialForm);

            if (logoPreview) URL.revokeObjectURL(logoPreview);
            if (bannerPreview) URL.revokeObjectURL(bannerPreview);

            setLogoPreview('');
            setBannerPreview('');
            setShowForm(false);

            await fetchSchools();
        } catch (err) {
            setError(
                err instanceof Error ? err.message : 'Something went wrong.'
            );
        } finally {
            setSaving(false);
        }
    };

    const totalSchools = schools.length;

    const activeSchools = schools.filter(
        (school) => school.status === 'active'
    ).length;

    const inactiveSchools = schools.filter(
        (school) => school.status === 'inactive'
    ).length;

    return (
        <div style={styles.container}>
            <div style={styles.heading}>
                <div>
                    <h2 style={styles.title}>School Management</h2>
                    <p style={styles.subtitle}>
                        Manage all registered schools on RamyaEdu.
                    </p>
                </div>

                <button
                    style={styles.addButton}
                    onClick={() => {
                        setShowForm(true);
                        setError('');
                        setSuccess('');
                    }}
                >
                    + Add New School
                </button>
            </div>

            {success && (
                <div style={styles.success}>{success}</div>
            )}

            {showForm && (
                <form style={styles.formCard} onSubmit={handleSave}>
                    <h2>Register New School</h2>

                    <p style={styles.subtitle}>
                        Enter school and School Admin information.
                    </p>

                    <h3>School Information</h3>

                    <div style={styles.formGrid}>
                        <div>
                            <label style={styles.label}>School Name *</label>
                            <input
                                style={styles.input}
                                required
                                value={form.name}
                                onChange={(e) => updateField('name', e.target.value)}
                                placeholder="Enter school name"
                            />
                        </div>

                        <div>
                            <label style={styles.label}>School Code *</label>
                            <input
                                style={styles.input}
                                required
                                value={form.schoolCode}
                                onChange={(e) =>
                                    updateField('schoolCode', e.target.value.toUpperCase())
                                }
                                placeholder="e.g. ABC001"
                            />
                        </div>

                        <div>
                            <label style={styles.label}>School Email *</label>
                            <input
                                style={styles.input}
                                type="email"
                                required
                                value={form.email}
                                onChange={(e) => updateField('email', e.target.value)}
                                placeholder="school@example.com"
                            />
                        </div>

                        <div>
                            <label style={styles.label}>School Mobile *</label>
                            <input
                                style={styles.input}
                                type="tel"
                                required
                                minLength={10}
                                maxLength={15}
                                value={form.phone}
                                onChange={(e) => updateField('phone', e.target.value)}
                                placeholder="Enter mobile number"
                            />
                        </div>

                        <div>
                            <label style={styles.label}>Principal Name</label>
                            <input
                                style={styles.input}
                                value={form.principalName}
                                onChange={(e) =>
                                    updateField('principalName', e.target.value)
                                }
                                placeholder="Enter principal name"
                            />
                        </div>

                        <div>
                            <label style={styles.label}>School Website</label>
                            <input
                                style={styles.input}
                                type="url"
                                value={form.website}
                                onChange={(e) => updateField('website', e.target.value)}
                                placeholder="https://example.com"
                            />
                        </div>

                        <div style={styles.fullWidth}>
                            <label style={styles.label}>Complete Address *</label>
                            <textarea
                                style={styles.textarea}
                                required
                                value={form.address}
                                onChange={(e) => updateField('address', e.target.value)}
                                placeholder="Enter complete school address"
                            />
                        </div>
                    </div>

                    <h3>School Admin Information</h3>

                    <div style={styles.formGrid}>
                        <div>
                            <label style={styles.label}>Admin Name *</label>
                            <input
                                style={styles.input}
                                required
                                value={form.adminName}
                                onChange={(e) => updateField('adminName', e.target.value)}
                                placeholder="Enter School Admin name"
                            />
                        </div>

                        <div>
                            <label style={styles.label}>Admin Email *</label>
                            <input
                                style={styles.input}
                                type="email"
                                required
                                value={form.adminEmail}
                                onChange={(e) => updateField('adminEmail', e.target.value)}
                                placeholder="admin@example.com"
                            />
                        </div>

                        <div>
                            <label style={styles.label}>Admin Mobile *</label>
                            <input
                                style={styles.input}
                                type="tel"
                                required
                                minLength={10}
                                maxLength={15}
                                value={form.adminPhone}
                                onChange={(e) => updateField('adminPhone', e.target.value)}
                                placeholder="Enter Admin mobile number"
                            />
                        </div>

                        <div>
                            <label style={styles.label}>Temporary Password *</label>
                            <input
                                style={styles.input}
                                type="password"
                                required
                                minLength={8}
                                autoComplete="new-password"
                                value={form.adminPassword}
                                onChange={(e) =>
                                    updateField('adminPassword', e.target.value)
                                }
                                placeholder="Minimum 8 characters"
                            />
                        </div>
                    </div>

                    <h3>School Branding (Optional)</h3>

                    <p style={styles.subtitle}>
                        Logo and banner preview only. Upload functionality will be connected separately.
                    </p>

                    <div style={styles.formGrid}>
                        <div>
                            <label style={styles.label}>School Logo</label>
                            <input
                                style={styles.input}
                                type="file"
                                accept="image/png,image/jpeg,image/webp"
                                onChange={(e) => handleImage(e.target.files?.[0], 'logo')}
                            />
                            {logoPreview && (
                                <img
                                    src={logoPreview}
                                    style={styles.logoPreview}
                                    alt="Logo preview"
                                />
                            )}
                        </div>

                        <div>
                            <label style={styles.label}>School Banner</label>
                            <input
                                style={styles.input}
                                type="file"
                                accept="image/png,image/jpeg,image/webp"
                                onChange={(e) => handleImage(e.target.files?.[0], 'banner')}
                            />
                            {bannerPreview && (
                                <img
                                    src={bannerPreview}
                                    style={styles.bannerPreview}
                                    alt="Banner preview"
                                />
                            )}
                        </div>
                    </div>

                    {error && (
                        <div style={styles.error}>{error}</div>
                    )}

                    <div style={styles.actions}>
                        <button
                            type="button"
                            style={styles.cancelButton}
                            onClick={resetForm}
                            disabled={saving}
                        >
                            Cancel
                        </button>

                        <button
                            type="submit"
                            style={styles.saveButton}
                            disabled={saving}
                        >
                            {saving ? 'Creating...' : 'Create School & Admin'}
                        </button>
                    </div>
                </form>
            )}

            <div style={styles.stats}>
                <div style={styles.card}>
                    <p>Total Schools</p>
                    <h2>{loading ? '...' : totalSchools}</h2>
                </div>

                <div style={styles.card}>
                    <p>Active Schools</p>
                    <h2>{loading ? '...' : activeSchools}</h2>
                </div>

                <div style={styles.card}>
                    <p>Inactive Schools</p>
                    <h2>{loading ? '...' : inactiveSchools}</h2>
                </div>
            </div>

            <div style={styles.tableContainer}>
                <div style={styles.tableHeading}>
                    <h3>Registered Schools</h3>

                    <input
                        type="search"
                        placeholder="Search schools or admin..."
                        value={search}
                        onChange={(e) => setSearch(e.target.value)}
                        style={styles.search}
                    />
                </div>

                {loading ? (
                    <div style={styles.empty}>Loading schools...</div>
                ) : error && !showForm ? (
                    <div style={styles.error}>{error}</div>
                ) : filteredSchools.length === 0 ? (
                    <div style={styles.empty}>
                        <div style={styles.emptyIcon}>🏫</div>
                        <h3>
                            {schools.length === 0
                                ? 'No Schools Registered Yet'
                                : 'No Matching Schools Found'}
                        </h3>
                        <p>Registered schools will appear here.</p>
                    </div>
                ) : (
                    <div style={styles.tableScroll}>
                        <table style={styles.table}>
                            <thead>
                                <tr>
                                    <th style={styles.th}>School Name</th>
                                    <th style={styles.th}>School Code</th>
                                    <th style={styles.th}>School Email</th>
                                    <th style={styles.th}>School Phone</th>
                                    <th style={styles.th}>Admin Name</th>
                                    <th style={styles.th}>Admin Email</th>
                                    <th style={styles.th}>Admin Phone</th>
                                    <th style={styles.th}>Status</th>
                                </tr>
                            </thead>

                            <tbody>
                                {filteredSchools.map((school) => (
                                    <tr key={school.id}>
                                        <td style={styles.td}>{school.name}</td>
                                        <td style={styles.td}>{school.schoolCode}</td>
                                        <td style={styles.td}>{school.email}</td>
                                        <td style={styles.td}>{school.phone}</td>
                                        <td style={styles.td}>{school.adminName || '-'}</td>
                                        <td style={styles.td}>{school.adminEmail || '-'}</td>
                                        <td style={styles.td}>{school.adminPhone || '-'}</td>
                                        <td style={styles.td}>
                                            <span
                                                style={
                                                    school.status === 'active'
                                                        ? styles.activeStatus
                                                        : styles.inactiveStatus
                                                }
                                            >
                                                {school.status}
                                            </span>
                                        </td>
                                    </tr>
                                ))}
                            </tbody>
                        </table>
                    </div>
                )}
            </div>
        </div>
    );
}

const styles: Record<string, React.CSSProperties> = {
    container: { padding: '30px', color: '#111827' },

    heading: {
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        flexWrap: 'wrap',
        gap: '15px',
        marginBottom: '28px',
    },

    title: { margin: 0, fontSize: '24px' },
    subtitle: { color: '#64748b', fontSize: '14px' },

    addButton: {
        background: '#2563eb',
        color: '#fff',
        border: 'none',
        borderRadius: '8px',
        padding: '12px 18px',
        fontWeight: 600,
        cursor: 'pointer',
    },

    formCard: {
        background: '#fff',
        border: '1px solid #e5e7eb',
        borderRadius: '12px',
        padding: '24px',
        marginBottom: '28px',
    },

    formGrid: {
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(240px, 1fr))',
        gap: '18px',
        margin: '20px 0',
    },

    fullWidth: { gridColumn: '1 / -1' },

    label: {
        display: 'block',
        fontSize: '13px',
        fontWeight: 600,
        marginBottom: '7px',
    },

    input: {
        width: '100%',
        padding: '11px',
        border: '1px solid #cbd5e1',
        borderRadius: '7px',
        boxSizing: 'border-box',
    },

    textarea: {
        width: '100%',
        minHeight: '85px',
        padding: '11px',
        border: '1px solid #cbd5e1',
        borderRadius: '7px',
        boxSizing: 'border-box',
    },

    logoPreview: {
        width: '100px',
        height: '100px',
        objectFit: 'contain',
        marginTop: '12px',
        border: '1px solid #e5e7eb',
        borderRadius: '8px',
    },

    bannerPreview: {
        width: '100%',
        maxHeight: '130px',
        objectFit: 'cover',
        marginTop: '12px',
        borderRadius: '8px',
    },

    actions: {
        display: 'flex',
        justifyContent: 'flex-end',
        gap: '12px',
        marginTop: '25px',
    },

    cancelButton: {
        padding: '11px 18px',
        border: '1px solid #cbd5e1',
        borderRadius: '7px',
        background: '#fff',
        cursor: 'pointer',
    },

    saveButton: {
        padding: '11px 18px',
        border: 'none',
        borderRadius: '7px',
        background: '#2563eb',
        color: '#fff',
        cursor: 'pointer',
        opacity: 1,
    },

    stats: {
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
        gap: '18px',
        marginBottom: '28px',
    },

    card: {
        background: '#fff',
        padding: '20px',
        border: '1px solid #e5e7eb',
        borderRadius: '10px',
    },

    tableContainer: {
        background: '#fff',
        border: '1px solid #e5e7eb',
        borderRadius: '12px',
        padding: '22px',
    },

    tableHeading: {
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        flexWrap: 'wrap',
        gap: '15px',
        marginBottom: '20px',
    },

    search: {
        padding: '10px 14px',
        border: '1px solid #cbd5e1',
        borderRadius: '7px',
        fontSize: '14px',
    },

    empty: {
        textAlign: 'center',
        padding: '55px 15px',
        color: '#64748b',
    },

    emptyIcon: { fontSize: '42px' },

    error: {
        padding: '15px',
        marginTop: '15px',
        color: '#b91c1c',
        background: '#fee2e2',
        borderRadius: '8px',
    },

    success: {
        padding: '15px',
        marginBottom: '20px',
        color: '#166534',
        background: '#dcfce7',
        borderRadius: '8px',
    },

    activeStatus: {
        display: 'inline-block',
        padding: '5px 10px',
        borderRadius: '20px',
        background: '#dcfce7',
        color: '#166534',
        fontSize: '12px',
        fontWeight: 600,
        textTransform: 'capitalize',
    },

    inactiveStatus: {
        display: 'inline-block',
        padding: '5px 10px',
        borderRadius: '20px',
        background: '#fee2e2',
        color: '#b91c1c',
        fontSize: '12px',
        fontWeight: 600,
        textTransform: 'capitalize',
    },

    tableScroll: { width: '100%', overflowX: 'auto' },

    table: {
        width: '100%',
        minWidth: '1050px',
        borderCollapse: 'collapse',
        textAlign: 'left',
    },

    th: {
        padding: '14px',
        background: '#f8fafc',
        borderBottom: '1px solid #e5e7eb',
        whiteSpace: 'nowrap',
    },

    td: {
        padding: '14px',
        borderBottom: '1px solid #e5e7eb',
        whiteSpace: 'nowrap',
    },
};
