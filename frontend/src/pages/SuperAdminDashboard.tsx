
import { useCallback, useEffect, useState } from 'react';
import AdminProfile from './AdminProfile';

import Sidebar from '../components/layout/Sidebar';
import Header from '../components/layout/Header';
import SchoolManagement from './SchoolManagement';
import { auth } from '../firebase';

interface School {
    id: string;
    name: string;
    schoolCode: string;
    email: string;
    phone: string;
    address?: string;
    status: string;
    createdAt?: unknown;
}

const API_URL =
    import.meta.env.VITE_API_BASE_URL || 'http://localhost:5000';

export default function SuperAdminDashboard() {
    const [activeMenu, setActiveMenu] = useState('Dashboard');
    const [schools, setSchools] = useState<School[]>([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState('');

    const fetchDashboardData = useCallback(async () => {
        try {
            setLoading(true);
            setError('');

            const user = auth.currentUser;

            if (!user) {
                throw new Error('Please login again to load dashboard data.');
            }

            const token = await user.getIdToken();

            const response = await fetch(`${API_URL}/api/schools`, {
                headers: {
                    Authorization: `Bearer ${token}`,
                },
            });

            const result = await response.json();

            if (!response.ok || !result.success) {
                throw new Error(
                    result.message || 'Unable to load school data.'
                );
            }

            setSchools(Array.isArray(result.schools) ? result.schools : []);
        } catch (err) {
            console.error('Dashboard data error:', err);
            setError(
                err instanceof Error
                    ? err.message
                    : 'Something went wrong while loading dashboard.'
            );
        } finally {
            setLoading(false);
        }
    }, []);

    useEffect(() => {
        if (activeMenu === 'Dashboard') {
            fetchDashboardData();
        }
    }, [activeMenu, fetchDashboardData]);

    const activeSchools = schools.filter(
        (school) => school.status?.toLowerCase() === 'active'
    ).length;

    const stats = [
        {
            title: 'Total Schools',
            value: schools.length.toString(),
            icon: '🏫',
            color: '#dbeafe',
        },
        {
            title: 'Active Schools',
            value: activeSchools.toString(),
            icon: '✅',
            color: '#dcfce7',
        },
        {
            title: 'Total Revenue',
            value: 'Not configured',
            icon: '₹',
            color: '#f3e8ff',
        },
    ];

    const getCreatedDate = (createdAt: unknown) => {
        if (!createdAt) return '—';

        try {
            let date: Date;

            if (
                typeof createdAt === 'object' &&
                createdAt !== null &&
                'seconds' in createdAt
            ) {
                date = new Date(
                    Number((createdAt as { seconds: number }).seconds) * 1000
                );
            } else if (
                typeof createdAt === 'object' &&
                createdAt !== null &&
                '_seconds' in createdAt
            ) {
                date = new Date(
                    Number((createdAt as { _seconds: number })._seconds) * 1000
                );
            } else {
                date = new Date(createdAt as string);
            }

            return Number.isNaN(date.getTime())
                ? '—'
                : date.toLocaleDateString('en-IN');
        } catch {
            return '—';
        }
    };

    const renderContent = () => {
        switch (activeMenu) {
            case 'Dashboard':
                return (
                    <div style={styles.content}>
                        <div style={styles.welcome}>
                            <div>
                                <h2>Dashboard Overview</h2>
                                <p>
                                    Monitor and manage your entire RamyaEdu platform.
                                </p>
                            </div>

                            <button
                                style={styles.refreshButton}
                                onClick={fetchDashboardData}
                                disabled={loading}
                            >
                                {loading ? 'Loading...' : '↻ Refresh'}
                            </button>
                        </div>

                        {error && (
                            <div style={styles.error}>
                                {error}
                            </div>
                        )}

                        <div style={styles.statsGrid}>
                            {stats.map((item) => (
                                <div key={item.title} style={styles.card}>
                                    <div
                                        style={{
                                            ...styles.icon,
                                            background: item.color,
                                        }}
                                    >
                                        {item.icon}
                                    </div>

                                    <div>
                                        <p style={styles.cardTitle}>
                                            {item.title}
                                        </p>

                                        <h2 style={styles.cardValue}>
                                            {loading ? '...' : item.value}
                                        </h2>
                                    </div>
                                </div>
                            ))}
                        </div>

                        <div style={styles.section}>
                            <div style={styles.sectionHeader}>
                                <div>
                                    <h3>Recently Registered Schools</h3>
                                    <p style={styles.subtitle}>
                                        Schools registered on RamyaEdu platform
                                    </p>
                                </div>
                            </div>

                            {loading ? (
                                <p style={styles.message}>
                                    Loading school data...
                                </p>
                            ) : schools.length === 0 ? (
                                <p style={styles.message}>
                                    No schools registered yet.
                                </p>
                            ) : (
                                <div style={styles.tableWrapper}>
                                    <table style={styles.table}>
                                        <thead>
                                            <tr>
                                                <th style={styles.th}>School Name</th>
                                                <th style={styles.th}>School Code</th>
                                                <th style={styles.th}>Email</th>
                                                <th style={styles.th}>Phone</th>
                                                <th style={styles.th}>Registered</th>
                                                <th style={styles.th}>Status</th>
                                            </tr>
                                        </thead>

                                        <tbody>
                                            {schools.slice(0, 5).map((school) => (
                                                <tr key={school.id}>
                                                    <td style={styles.td}>
                                                        <strong>{school.name}</strong>
                                                    </td>

                                                    <td style={styles.td}>
                                                        {school.schoolCode}
                                                    </td>

                                                    <td style={styles.td}>
                                                        {school.email}
                                                    </td>

                                                    <td style={styles.td}>
                                                        {school.phone}
                                                    </td>

                                                    <td style={styles.td}>
                                                        {getCreatedDate(school.createdAt)}
                                                    </td>

                                                    <td style={styles.td}>
                                                        <span
                                                            style={{
                                                                ...styles.status,
                                                                background:
                                                                    school.status?.toLowerCase() === 'active'
                                                                        ? '#dcfce7'
                                                                        : '#fee2e2',
                                                                color:
                                                                    school.status?.toLowerCase() === 'active'
                                                                        ? '#166534'
                                                                        : '#991b1b',
                                                            }}
                                                        >
                                                            {school.status || 'Unknown'}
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

            case 'School Management':
                return <SchoolManagement />;

            case 'Admin Profile':
                return <AdminProfile />;

            case 'Subscription Management':
            case 'Payment Management':
            case 'Platform Settings':
                return (
                    <div style={styles.content}>
                        <div style={styles.section}>
                            <h2>{activeMenu}</h2>
                            <p>
                                This module will be implemented in the upcoming
                                development phase.
                            </p>
                        </div>
                    </div>
                );

            default:
                return null;
        }
    };

    return (
        <div style={styles.container}>
            <Sidebar
                activeMenu={activeMenu}
                onMenuChange={setActiveMenu}
            />

            <main style={styles.main}>
                <Header
                    onProfileClick={() => setActiveMenu('Admin Profile')}
                    onLogout={async () => {
                        const { signOut } = await import('firebase/auth');
                        await signOut(auth);
                        window.location.reload();
                    }}
                />

                {renderContent()}
            </main>
        </div>
    );
}

const styles: Record<string, React.CSSProperties> = {
    container: {
        display: 'flex',
        width: '100%',
        minHeight: '100vh',
        background: '#f8fafc',
        fontFamily: 'Arial, sans-serif',
    },
    main: {
        flex: 1,
        minWidth: 0,
    },
    content: {
        padding: '30px',
        width: '100%',
        boxSizing: 'border-box',
    },
    welcome: {
        marginBottom: '28px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        gap: '16px',
        flexWrap: 'wrap',
    },
    refreshButton: {
        padding: '10px 18px',
        border: 'none',
        borderRadius: '8px',
        background: '#2563eb',
        color: '#ffffff',
        cursor: 'pointer',
        fontWeight: 600,
    },
    statsGrid: {
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(210px, 1fr))',
        gap: '20px',
    },
    card: {
        background: '#ffffff',
        borderRadius: '12px',
        padding: '22px',
        display: 'flex',
        alignItems: 'center',
        gap: '16px',
        boxShadow: '0 2px 8px rgba(0,0,0,0.04)',
        border: '1px solid #e5e7eb',
    },
    icon: {
        width: '52px',
        height: '52px',
        borderRadius: '12px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        fontSize: '24px',
        flexShrink: 0,
    },
    cardTitle: {
        margin: 0,
        color: '#64748b',
        fontSize: '13px',
    },
    cardValue: {
        margin: '8px 0 0',
        color: '#111827',
        fontSize: '23px',
    },
    section: {
        marginTop: '28px',
        padding: '25px',
        background: '#ffffff',
        border: '1px solid #e5e7eb',
        borderRadius: '12px',
        minWidth: 0,
    },
    sectionHeader: {
        marginBottom: '20px',
    },
    subtitle: {
        marginTop: '6px',
        color: '#64748b',
        fontSize: '13px',
    },
    tableWrapper: {
        width: '100%',
        overflowX: 'auto',
    },
    table: {
        width: '100%',
        minWidth: '850px',
        borderCollapse: 'collapse',
        textAlign: 'left',
    },
    th: {
        padding: '14px 12px',
        background: '#f8fafc',
        color: '#475569',
        fontSize: '13px',
        borderBottom: '1px solid #e2e8f0',
        whiteSpace: 'nowrap',
    },
    td: {
        padding: '15px 12px',
        color: '#334155',
        fontSize: '13px',
        borderBottom: '1px solid #f1f5f9',
    },
    status: {
        display: 'inline-block',
        padding: '5px 10px',
        borderRadius: '20px',
        fontSize: '12px',
        fontWeight: 600,
    },
    message: {
        color: '#64748b',
        padding: '20px 0',
    },
    error: {
        background: '#fee2e2',
        color: '#991b1b',
        border: '1px solid #fecaca',
        padding: '12px 16px',
        borderRadius: '8px',
        marginBottom: '20px',
    },
};
