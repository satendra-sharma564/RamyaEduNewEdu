
import { useEffect, useRef, useState } from 'react';
import { signOut } from 'firebase/auth';

import { auth } from '../firebase';
import AdminProfile from './AdminProfile';
import SchoolBranding from './SchoolBranding';
import SchoolDocuments from './SchoolDocuments';

const API_URL =
    import.meta.env.VITE_API_BASE_URL || 'http://localhost:5000';

interface DriveStatus {
    connected: boolean;
    accountEmail: string | null;
    connectedAt: string | null;
}

export default function SchoolAdminDashboard() {
    const [activeMenu, setActiveMenu] = useState('Dashboard');
    const [loggingOut, setLoggingOut] = useState(false);

    const [driveStatus, setDriveStatus] = useState<DriveStatus>({
        connected: false,
        accountEmail: null,
        connectedAt: null,
    });

    const [driveLoading, setDriveLoading] = useState(true);
    const [driveActionLoading, setDriveActionLoading] = useState(false);
    const [driveMessage, setDriveMessage] = useState('');
    const [driveError, setDriveError] = useState(false);

    const [schoolLogo, setSchoolLogo] = useState<string | null>(null);
    const logoUrlRef = useRef<string | null>(null);

    // Load Google Drive connection status
    const loadDriveStatus = async () => {
        try {
            const user = auth.currentUser;

            if (!user) {
                throw new Error('Please login again.');
            }

            const token = await user.getIdToken();

            const response = await fetch(
                `${API_URL}/api/google-drive/status`,
                {
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                }
            );

            const data = await response.json();

            if (!response.ok) {
                throw new Error(
                    data.message || 'Unable to load Google Drive status'
                );
            }

            setDriveStatus({
                connected: data.connected === true,
                accountEmail: data.accountEmail || null,
                connectedAt: data.connectedAt || null,
            });

            setDriveError(false);
        } catch (error) {
            console.error('Google Drive status error:', error);

            setDriveError(true);
            setDriveMessage(
                error instanceof Error
                    ? error.message
                    : 'Unable to load Google Drive status'
            );
        } finally {
            setDriveLoading(false);
        }
    };

    // Load school logo from Google Drive
    const loadSchoolLogo = async () => {
        try {
            const user = auth.currentUser;

            if (!user) return;

            const token = await user.getIdToken();

            const response = await fetch(
                `${API_URL}/api/google-drive/branding`,
                {
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                }
            );

            const data = await response.json();

            if (!response.ok || !data.success) {
                throw new Error(
                    data.message || 'Unable to load school branding'
                );
            }

            const logo = data.assets?.logo;

            if (!logo?.fileId) {
                if (logoUrlRef.current) {
                    URL.revokeObjectURL(logoUrlRef.current);
                    logoUrlRef.current = null;
                }

                setSchoolLogo(null);
                return;
            }

            const imageResponse = await fetch(
                `${API_URL}/api/google-drive/assets/logo/${encodeURIComponent(
                    logo.fileId
                )}`,
                {
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                }
            );

            if (!imageResponse.ok) {
                throw new Error('Unable to load school logo image');
            }

            const imageBlob = await imageResponse.blob();
            const newLogoUrl = URL.createObjectURL(imageBlob);

            if (logoUrlRef.current) {
                URL.revokeObjectURL(logoUrlRef.current);
            }

            logoUrlRef.current = newLogoUrl;
            setSchoolLogo(newLogoUrl);
        } catch (error) {
            console.error('School logo loading error:', error);
        }
    };

    // Initial loading and Google OAuth callback
    useEffect(() => {
        const params = new URLSearchParams(window.location.search);
        const googleDriveResult = params.get('googleDrive');
        const callbackMessage = params.get('message');

        if (googleDriveResult === 'connected') {
            setDriveMessage('Google Drive connected successfully!');
            setDriveError(false);
            setActiveMenu('Google Drive');
        } else if (googleDriveResult === 'error') {
            setDriveMessage(
                callbackMessage || 'Google Drive connection failed.'
            );
            setDriveError(true);
            setActiveMenu('Google Drive');
        }

        if (googleDriveResult) {
            window.history.replaceState(
                {},
                document.title,
                window.location.pathname
            );
        }

        void loadDriveStatus();
        void loadSchoolLogo();

        return () => {
            if (logoUrlRef.current) {
                URL.revokeObjectURL(logoUrlRef.current);
                logoUrlRef.current = null;
            }
        };
    }, []);

    // Connect Google Drive
    const handleConnectDrive = async () => {
        try {
            setDriveActionLoading(true);
            setDriveMessage('');
            setDriveError(false);

            const user = auth.currentUser;

            if (!user) {
                throw new Error('Please login again.');
            }

            const token = await user.getIdToken();

            const response = await fetch(
                `${API_URL}/api/google-drive/connect`,
                {
                    method: 'GET',
                    headers: {
                        Authorization: `Bearer ${token}`,
                        Accept: 'application/json',
                    },
                }
            );

            const data = await response.json();

            if (!response.ok || !data.authorizationUrl) {
                throw new Error(
                    data.message || 'Unable to start Google Drive connection'
                );
            }

            window.location.href = data.authorizationUrl;
        } catch (error) {
            console.error('Google Drive connect error:', error);

            setDriveError(true);
            setDriveMessage(
                error instanceof Error
                    ? error.message
                    : 'Google Drive connection failed'
            );

            setDriveActionLoading(false);
        }
    };

    // Disconnect Google Drive
    const handleDisconnectDrive = async () => {
        const confirmed = window.confirm(
            'Are you sure you want to disconnect Google Drive? Existing files in Google Drive will NOT be deleted.'
        );

        if (!confirmed) return;

        try {
            setDriveActionLoading(true);
            setDriveMessage('');
            setDriveError(false);

            const user = auth.currentUser;

            if (!user) {
                throw new Error('Please login again.');
            }

            const token = await user.getIdToken();

            const response = await fetch(
                `${API_URL}/api/google-drive/disconnect`,
                {
                    method: 'POST',
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                }
            );

            const data = await response.json();

            if (!response.ok) {
                throw new Error(
                    data.message || 'Unable to disconnect Google Drive'
                );
            }

            setDriveStatus({
                connected: false,
                accountEmail: null,
                connectedAt: null,
            });

            setDriveMessage(
                data.message || 'Google Drive disconnected successfully.'
            );

            if (logoUrlRef.current) {
                URL.revokeObjectURL(logoUrlRef.current);
                logoUrlRef.current = null;
            }

            setSchoolLogo(null);
        } catch (error) {
            console.error('Google Drive disconnect error:', error);

            setDriveError(true);
            setDriveMessage(
                error instanceof Error
                    ? error.message
                    : 'Google Drive disconnect failed'
            );
        } finally {
            setDriveActionLoading(false);
        }
    };

    // Logout
    const handleLogout = async () => {
        try {
            setLoggingOut(true);
            await signOut(auth);
            window.location.reload();
        } catch (error) {
            console.error('Logout error:', error);
            alert('Logout failed. Please try again.');
            setLoggingOut(false);
        }
    };

    // Google Drive card
    const renderDriveCard = () => (
        <div style={styles.card}>
            <div style={styles.driveHeading}>
                <div style={styles.driveIcon}>☁️</div>

                <div>
                    <h2 style={styles.cardTitle}>
                        Google Drive Integration
                    </h2>

                    <p style={styles.muted}>
                        Manage your school's Google Drive connection.
                    </p>
                </div>
            </div>

            <div style={styles.statusRow}>
                <span style={styles.statusLabel}>
                    Connection Status
                </span>

                {driveLoading ? (
                    <span style={styles.pendingStatus}>
                        Checking...
                    </span>
                ) : (
                    <span
                        style={
                            driveStatus.connected
                                ? styles.connectedStatus
                                : styles.disconnectedStatus
                        }
                    >
                        {driveStatus.connected
                            ? 'Connected'
                            : 'Not Connected'}
                    </span>
                )}
            </div>

            {driveStatus.connected && (
                <div style={styles.accountBox}>
                    <p style={styles.accountLabel}>
                        Connected Google Account
                    </p>

                    <strong>{driveStatus.accountEmail}</strong>

                    {driveStatus.connectedAt && (
                        <p style={styles.muted}>
                            Connected on:{' '}
                            {new Date(
                                driveStatus.connectedAt
                            ).toLocaleString()}
                        </p>
                    )}
                </div>
            )}

            {driveMessage && (
                <div
                    style={
                        driveError
                            ? styles.errorMessage
                            : styles.successMessage
                    }
                >
                    {driveMessage}
                </div>
            )}

            <div style={styles.driveActions}>
                {!driveStatus.connected ? (
                    <button
                        style={styles.connectButton}
                        onClick={handleConnectDrive}
                        disabled={driveLoading || driveActionLoading}
                    >
                        {driveActionLoading
                            ? 'Please wait...'
                            : 'Connect Google Drive'}
                    </button>
                ) : (
                    <button
                        style={styles.disconnectButton}
                        onClick={handleDisconnectDrive}
                        disabled={driveActionLoading}
                    >
                        {driveActionLoading
                            ? 'Please wait...'
                            : 'Disconnect Google Drive'}
                    </button>
                )}

                <button
                    style={styles.refreshButton}
                    onClick={() => {
                        setDriveLoading(true);
                        setDriveError(false);
                        void loadDriveStatus();
                    }}
                    disabled={driveLoading || driveActionLoading}
                >
                    Refresh Status
                </button>
            </div>

            <div style={styles.infoBox}>
                <strong>Important:</strong>

                <p>
                    Your school logo, banner and documents will be stored
                    in your school's connected Google Drive.
                </p>

                <p>
                    Disconnecting Google Drive will not delete files
                    already stored in your Google Account.
                </p>
            </div>
        </div>
    );

    return (
        <div style={styles.container}>
            {/* Sidebar */}
            <aside style={styles.sidebar}>
                <div style={styles.logo}>
                    <div style={styles.brandRow}>
                        {schoolLogo ? (
                            <img
                                src={schoolLogo}
                                alt="School Logo"
                                style={styles.sidebarLogo}
                            />
                        ) : (
                            <div style={styles.logoPlaceholder}>
                                R
                            </div>
                        )}

                        <h2>RamyaEdu</h2>
                    </div>

                    <p>School Admin Panel</p>
                </div>

                <div style={styles.menuLabel}>
                    MAIN MENU
                </div>

                <nav>
                    <button
                        onClick={() => {
                            setActiveMenu('Dashboard');
                            void loadSchoolLogo();
                        }}
                        style={{
                            ...styles.menuItem,
                            ...(activeMenu === 'Dashboard'
                                ? styles.activeMenu
                                : {}),
                        }}
                    >
                        <span>🏠</span>
                        <span>Dashboard</span>
                    </button>

                    <button
                        onClick={() => setActiveMenu('Google Drive')}
                        style={{
                            ...styles.menuItem,
                            ...(activeMenu === 'Google Drive'
                                ? styles.activeMenu
                                : {}),
                        }}
                    >
                        <span>☁️</span>
                        <span>Google Drive</span>
                    </button>

                    <button
                        onClick={() => setActiveMenu('School Branding')}
                        style={{
                            ...styles.menuItem,
                            ...(activeMenu === 'School Branding'
                                ? styles.activeMenu
                                : {}),
                        }}
                    >
                        <span>🖼️</span>
                        <span>School Branding</span>
                    </button>

                    <button
                        onClick={() => setActiveMenu('School Documents')}
                        style={{
                            ...styles.menuItem,
                            ...(activeMenu === 'School Documents'
                                ? styles.activeMenu
                                : {}),
                        }}
                    >
                        <span>📁</span>
                        <span>School Documents</span>
                    </button>

                    <button
                        onClick={() => setActiveMenu('School Settings')}
                        style={{
                            ...styles.menuItem,
                            ...(activeMenu === 'School Settings'
                                ? styles.activeMenu
                                : {}),
                        }}
                    >
                        <span>⚙️</span>
                        <span>School Settings</span>
                    </button>
                </nav>

                <button
                    onClick={() => setActiveMenu('Admin Profile')}
                    style={{
                        ...styles.footer,
                        ...(activeMenu === 'Admin Profile'
                            ? styles.activeProfile
                            : {}),
                    }}
                >
                    <div style={styles.avatar}>SA</div>

                    <div style={styles.profileText}>
                        <strong>School Admin</strong>
                        <p>Admin Profile</p>
                    </div>

                    <span style={styles.arrow}>›</span>
                </button>
            </aside>

            {/* Main Content */}
            <main style={styles.main}>
                <header style={styles.header}>
                    <div>
                        <h2 style={styles.headerTitle}>
                            {activeMenu === 'Dashboard'
                                ? 'School Dashboard'
                                : activeMenu}
                        </h2>

                        <p style={styles.headerSubtitle}>
                            Welcome to your RamyaEdu School Panel
                        </p>
                    </div>

                    <div style={styles.headerActions}>
                        {schoolLogo && (
                            <img
                                src={schoolLogo}
                                alt="School Logo"
                                style={styles.headerLogo}
                            />
                        )}

                        <button
                            style={styles.profileButton}
                            onClick={() => setActiveMenu('Admin Profile')}
                            title="Open Admin Profile"
                        >
                            <div style={styles.headerAvatar}>SA</div>
                            <span>Admin Profile</span>
                        </button>

                        <button
                            style={styles.logoutButton}
                            onClick={handleLogout}
                            disabled={loggingOut}
                        >
                            {loggingOut
                                ? 'Logging out...'
                                : 'Logout'}
                        </button>
                    </div>
                </header>

                <div style={styles.content}>
                    {activeMenu === 'Dashboard' && (
                        <>
                            <h2>School Dashboard</h2>

                            <p style={styles.description}>
                                Welcome to your School Admin Panel.
                            </p>

                            {renderDriveCard()}
                        </>
                    )}

                    {activeMenu === 'Admin Profile' && (
                        <AdminProfile />
                    )}

                    {activeMenu === 'Google Drive' && (
                        renderDriveCard()
                    )}

                    {activeMenu === 'School Branding' && (
                        <SchoolBranding />
                    )}

                    {activeMenu === 'School Documents' && (
                        <SchoolDocuments />
                    )}

                    {activeMenu === 'School Settings' && (
                        <div style={styles.card}>
                            <h2>School Settings</h2>

                            <p style={styles.muted}>
                                School settings module will be implemented
                                in the upcoming development phase.
                            </p>
                        </div>
                    )}
                </div>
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

    sidebar: {
        width: '260px',
        minHeight: '100vh',
        background: '#111827',
        color: '#ffffff',
        padding: '24px 16px',
        display: 'flex',
        flexDirection: 'column',
        boxSizing: 'border-box',
        flexShrink: 0,
    },

    logo: {
        padding: '0 12px 30px',
        borderBottom: '1px solid #374151',
        marginBottom: '28px',
    },

    brandRow: {
        display: 'flex',
        alignItems: 'center',
        gap: '12px',
    },

    sidebarLogo: {
        width: '48px',
        height: '48px',
        objectFit: 'contain',
        borderRadius: '8px',
        background: '#ffffff',
        padding: '3px',
        flexShrink: 0,
    },

    logoPlaceholder: {
        width: '48px',
        height: '48px',
        borderRadius: '8px',
        background: '#2563eb',
        color: '#ffffff',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        fontSize: '25px',
        fontWeight: 700,
        flexShrink: 0,
    },

    menuLabel: {
        color: '#9ca3af',
        fontSize: '11px',
        fontWeight: 700,
        padding: '0 12px',
        marginBottom: '12px',
        letterSpacing: '1px',
    },

    menuItem: {
        width: '100%',
        display: 'flex',
        alignItems: 'center',
        gap: '12px',
        padding: '13px 12px',
        marginBottom: '7px',
        border: 'none',
        borderRadius: '8px',
        background: 'transparent',
        color: '#d1d5db',
        cursor: 'pointer',
        textAlign: 'left',
        fontSize: '14px',
    },

    activeMenu: {
        background: '#2563eb',
        color: '#ffffff',
    },

    footer: {
        width: '100%',
        display: 'flex',
        alignItems: 'center',
        gap: '12px',
        marginTop: 'auto',
        padding: '18px 8px 10px',
        border: 'none',
        borderTop: '1px solid #374151',
        borderRadius: '8px',
        background: 'transparent',
        color: '#ffffff',
        cursor: 'pointer',
        textAlign: 'left',
        fontSize: '13px',
    },

    activeProfile: {
        background: '#1f2937',
    },

    avatar: {
        width: '38px',
        height: '38px',
        borderRadius: '50%',
        background: '#2563eb',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        fontWeight: 700,
        flexShrink: 0,
    },

    profileText: {
        flex: 1,
    },

    arrow: {
        fontSize: '24px',
        color: '#9ca3af',
    },

    main: {
        flex: 1,
        minWidth: 0,
    },

    header: {
        minHeight: '85px',
        background: '#ffffff',
        borderBottom: '1px solid #e5e7eb',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        padding: '16px 30px',
        boxSizing: 'border-box',
        gap: '16px',
        flexWrap: 'wrap',
    },

    headerTitle: {
        margin: 0,
        fontSize: '21px',
        color: '#111827',
    },

    headerSubtitle: {
        margin: '6px 0 0',
        fontSize: '13px',
        color: '#6b7280',
    },

    headerActions: {
        display: 'flex',
        alignItems: 'center',
        gap: '16px',
        flexWrap: 'wrap',
    },

    headerLogo: {
        width: '44px',
        height: '44px',
        objectFit: 'contain',
        borderRadius: '8px',
        background: '#ffffff',
        padding: '3px',
        border: '1px solid #e5e7eb',
    },

    profileButton: {
        display: 'flex',
        alignItems: 'center',
        gap: '9px',
        border: 'none',
        background: 'transparent',
        cursor: 'pointer',
        color: '#111827',
        fontWeight: 600,
    },

    headerAvatar: {
        width: '36px',
        height: '36px',
        borderRadius: '50%',
        background: '#dbeafe',
        color: '#1d4ed8',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        fontWeight: 700,
    },

    logoutButton: {
        padding: '10px 18px',
        background: '#dc2626',
        color: '#ffffff',
        border: 'none',
        borderRadius: '7px',
        cursor: 'pointer',
        fontWeight: 600,
    },

    content: {
        padding: '30px',
        boxSizing: 'border-box',
    },

    description: {
        color: '#64748b',
        fontSize: '14px',
    },

    card: {
        background: '#ffffff',
        padding: '24px',
        borderRadius: '12px',
        maxWidth: '700px',
        marginTop: '24px',
        boxShadow: '0 2px 10px rgba(0,0,0,0.05)',
        border: '1px solid #e5e7eb',
    },

    cardTitle: {
        margin: '0 0 6px',
        color: '#111827',
    },

    driveHeading: {
        display: 'flex',
        alignItems: 'center',
        gap: '15px',
        marginBottom: '24px',
    },

    driveIcon: {
        fontSize: '36px',
    },

    muted: {
        color: '#64748b',
        fontSize: '14px',
        margin: '5px 0',
    },

    statusRow: {
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        gap: '12px',
        padding: '16px 0',
        borderTop: '1px solid #e5e7eb',
        borderBottom: '1px solid #e5e7eb',
        flexWrap: 'wrap',
    },

    statusLabel: {
        fontWeight: 600,
        color: '#374151',
    },

    connectedStatus: {
        color: '#15803d',
        background: '#dcfce7',
        padding: '7px 12px',
        borderRadius: '20px',
        fontSize: '13px',
        fontWeight: 700,
    },

    disconnectedStatus: {
        color: '#b91c1c',
        background: '#fee2e2',
        padding: '7px 12px',
        borderRadius: '20px',
        fontSize: '13px',
        fontWeight: 700,
    },

    pendingStatus: {
        color: '#92400e',
        background: '#fef3c7',
        padding: '7px 12px',
        borderRadius: '20px',
        fontSize: '13px',
    },

    accountBox: {
        background: '#f8fafc',
        padding: '16px',
        borderRadius: '8px',
        marginTop: '16px',
        overflowWrap: 'anywhere',
    },

    accountLabel: {
        color: '#64748b',
        fontSize: '13px',
        margin: '0 0 7px',
    },

    driveActions: {
        display: 'flex',
        gap: '12px',
        flexWrap: 'wrap',
        marginTop: '22px',
    },

    connectButton: {
        padding: '12px 18px',
        border: 'none',
        borderRadius: '7px',
        background: '#2563eb',
        color: '#ffffff',
        fontWeight: 600,
        cursor: 'pointer',
    },

    disconnectButton: {
        padding: '12px 18px',
        border: 'none',
        borderRadius: '7px',
        background: '#dc2626',
        color: '#ffffff',
        fontWeight: 600,
        cursor: 'pointer',
    },

    refreshButton: {
        padding: '12px 18px',
        border: '1px solid #cbd5e1',
        borderRadius: '7px',
        background: '#ffffff',
        color: '#334155',
        fontWeight: 600,
        cursor: 'pointer',
    },

    infoBox: {
        marginTop: '24px',
        padding: '15px',
        background: '#eff6ff',
        borderRadius: '8px',
        color: '#1e40af',
        fontSize: '13px',
        lineHeight: 1.6,
    },

    successMessage: {
        marginTop: '16px',
        padding: '12px',
        background: '#dcfce7',
        color: '#166534',
        borderRadius: '7px',
        fontSize: '14px',
        overflowWrap: 'anywhere',
    },

    errorMessage: {
        marginTop: '16px',
        padding: '12px',
        background: '#fee2e2',
        color: '#991b1b',
        borderRadius: '7px',
        fontSize: '14px',
        overflowWrap: 'anywhere',
    },
};
