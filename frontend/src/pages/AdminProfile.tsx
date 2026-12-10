
import { useEffect, useState } from 'react';
import { auth } from '../firebase';

const API_URL =
    import.meta.env.VITE_API_BASE_URL || 'http://localhost:5000';

interface Profile {
    uid: string;
    name: string;
    email: string;
    phone: string;
    role: string;
    schoolId?: string | null;
    photoURL?: string;
}

export default function AdminProfile() {
    const [profile, setProfile] = useState<Profile | null>(null);
    const [name, setName] = useState('');
    const [phone, setPhone] = useState('');
    const [editing, setEditing] = useState(false);
    const [loading, setLoading] = useState(true);
    const [saving, setSaving] = useState(false);
    const [error, setError] = useState('');
    const [message, setMessage] = useState('');

    const getToken = async () => {
        const user = auth.currentUser;

        if (!user) {
            throw new Error('Please login again.');
        }

        return user.getIdToken();
    };

    const loadProfile = async () => {
        try {
            setLoading(true);
            setError('');

            const token = await getToken();

            const response = await fetch(
                `${API_URL}/api/auth/profile`,
                {
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                }
            );

            const result = await response.json();

            if (!response.ok || !result.success) {
                throw new Error(result.message || 'Unable to load profile.');
            }

            setProfile(result.profile);
            setName(result.profile.name || '');
            setPhone(result.profile.phone || '');
        } catch (err) {
            setError(
                err instanceof Error ? err.message : 'Unable to load profile.'
            );
        } finally {
            setLoading(false);
        }
    };

    useEffect(() => {
        void loadProfile();
    }, []);

    const handleSave = async () => {
        try {
            setSaving(true);
            setError('');
            setMessage('');

            const token = await getToken();

            const response = await fetch(
                `${API_URL}/api/auth/profile`,
                {
                    method: 'PUT',
                    headers: {
                        'Content-Type': 'application/json',
                        Authorization: `Bearer ${token}`,
                    },
                    body: JSON.stringify({
                        name,
                        phone,
                    }),
                }
            );

            const result = await response.json();

            if (!response.ok || !result.success) {
                throw new Error(result.message || 'Profile update failed.');
            }

            setProfile((previous) =>
                previous
                    ? {
                        ...previous,
                        name: result.profile.name,
                        phone: result.profile.phone,
                    }
                    : previous
            );

            setEditing(false);
            setMessage('Profile updated successfully!');
        } catch (err) {
            setError(
                err instanceof Error ? err.message : 'Profile update failed.'
            );
        } finally {
            setSaving(false);
        }
    };

    if (loading) {
        return <div style={styles.page}>Loading profile...</div>;
    }

    if (error && !profile) {
        return <div style={styles.page}>
            <p style={styles.error}>{error}</p>
            <button style={styles.button} onClick={loadProfile}>
                Retry
            </button>
        </div>;
    }

    if (!profile) {
        return <div style={styles.page}>Profile not available.</div>;
    }

    return (
        <div style={styles.page}>
            <div style={styles.heading}>
                <div>
                    <h2 style={styles.title}>My Profile</h2>
                    <p style={styles.subtitle}>
                        View and manage your RamyaEdu account information.
                    </p>
                </div>
            </div>

            <div style={styles.card}>
                <div style={styles.profileTop}>
                    <div style={styles.avatar}>
                        {profile.name?.charAt(0).toUpperCase() || 'A'}
                    </div>

                    <div>
                        <h3 style={styles.profileName}>{profile.name}</h3>
                        <p style={styles.role}>
                            {profile.role.replace('_', ' ').toUpperCase()}
                        </p>
                    </div>
                </div>

                {message && <p style={styles.success}>{message}</p>}
                {error && <p style={styles.error}>{error}</p>}

                <div style={styles.fields}>
                    <label style={styles.label}>Full Name</label>
                    <input
                        style={styles.input}
                        value={name}
                        disabled={!editing}
                        onChange={(e) => setName(e.target.value)}
                    />

                    <label style={styles.label}>Email Address</label>
                    <input
                        style={styles.input}
                        value={profile.email}
                        disabled
                    />

                    <label style={styles.label}>Mobile Number</label>
                    <input
                        style={styles.input}
                        value={phone}
                        disabled={!editing}
                        onChange={(e) => setPhone(e.target.value)}
                    />

                    {profile.schoolId && (
                        <>
                            <label style={styles.label}>School Code</label>
                            <input
                                style={styles.input}
                                value={profile.schoolId}
                                disabled
                            />
                        </>
                    )}
                </div>

                <div style={styles.actions}>
                    {!editing ? (
                        <button
                            style={styles.button}
                            onClick={() => {
                                setName(profile.name);
                                setPhone(profile.phone);
                                setEditing(true);
                            }}
                        >
                            Edit Profile
                        </button>
                    ) : (
                        <>
                            <button
                                style={styles.cancelButton}
                                onClick={() => {
                                    setName(profile.name);
                                    setPhone(profile.phone);
                                    setEditing(false);
                                    setError('');
                                }}
                            >
                                Cancel
                            </button>

                            <button
                                style={styles.button}
                                onClick={handleSave}
                                disabled={saving}
                            >
                                {saving ? 'Saving...' : 'Save Changes'}
                            </button>
                        </>
                    )}
                </div>
            </div>
        </div>
    );
}

const styles: Record<string, React.CSSProperties> = {
    page: {
        padding: '30px',
        minHeight: 'calc(100vh - 85px)',
        background: '#f8fafc',
        fontFamily: 'Arial, sans-serif',
        boxSizing: 'border-box',
    },
    heading: {
        marginBottom: '25px',
    },
    title: {
        margin: 0,
        color: '#111827',
        fontSize: '24px',
    },
    subtitle: {
        color: '#64748b',
        fontSize: '14px',
    },
    card: {
        maxWidth: '750px',
        background: '#ffffff',
        padding: '30px',
        borderRadius: '12px',
        border: '1px solid #e5e7eb',
        boxShadow: '0 2px 8px rgba(0,0,0,0.04)',
    },
    profileTop: {
        display: 'flex',
        alignItems: 'center',
        gap: '18px',
        paddingBottom: '25px',
        borderBottom: '1px solid #e5e7eb',
        marginBottom: '25px',
    },
    avatar: {
        width: '70px',
        height: '70px',
        borderRadius: '50%',
        background: '#dbeafe',
        color: '#1d4ed8',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        fontSize: '28px',
        fontWeight: 700,
    },
    profileName: {
        margin: 0,
        color: '#111827',
    },
    role: {
        color: '#64748b',
        fontSize: '12px',
    },
    fields: {
        display: 'flex',
        flexDirection: 'column',
        gap: '10px',
    },
    label: {
        color: '#374151',
        fontSize: '13px',
        fontWeight: 600,
        marginTop: '8px',
    },
    input: {
        width: '100%',
        padding: '12px',
        border: '1px solid #d1d5db',
        borderRadius: '7px',
        boxSizing: 'border-box',
        fontSize: '14px',
        background: '#ffffff',
        color: '#111827',
    },
    actions: {
        display: 'flex',
        justifyContent: 'flex-end',
        gap: '12px',
        marginTop: '25px',
    },
    button: {
        padding: '12px 22px',
        background: '#2563eb',
        color: '#ffffff',
        border: 'none',
        borderRadius: '7px',
        cursor: 'pointer',
        fontWeight: 600,
    },
    cancelButton: {
        padding: '12px 22px',
        background: '#e5e7eb',
        color: '#374151',
        border: 'none',
        borderRadius: '7px',
        cursor: 'pointer',
        fontWeight: 600,
    },
    success: {
        padding: '12px',
        background: '#dcfce7',
        color: '#166534',
        borderRadius: '7px',
    },
    error: {
        padding: '12px',
        background: '#fee2e2',
        color: '#991b1b',
        borderRadius: '7px',
    },
};
