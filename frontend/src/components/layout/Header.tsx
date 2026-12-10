
interface HeaderProps {
    onProfileClick: () => void;
    onLogout: () => void;
}

export default function Header({
    onProfileClick,
    onLogout,
}: HeaderProps) {
    return (
        <header style={styles.header}>
            <div>
                <h2 style={styles.title}>Super Admin Dashboard</h2>
                <p style={styles.subtitle}>
                    Welcome to RamyaEdu Platform
                </p>
            </div>

            <div style={styles.rightSection}>
                <button style={styles.notification}>🔔</button>

                <button
                    style={styles.profile}
                    onClick={onProfileClick}
                    title="Open Admin Profile"
                >
                    <div style={styles.avatar}>SA</div>
                    <div>
                        <strong>Super Admin</strong>
                        <p style={styles.role}>Administrator</p>
                    </div>
                </button>

                <button
                    style={styles.logout}
                    onClick={onLogout}
                >
                    Logout
                </button>
            </div>
        </header>
    );
}

const styles: Record<string, React.CSSProperties> = {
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
    },
    title: {
        margin: 0,
        fontSize: '21px',
        color: '#111827',
    },
    subtitle: {
        margin: '6px 0 0',
        fontSize: '13px',
        color: '#6b7280',
    },
    rightSection: {
        display: 'flex',
        alignItems: 'center',
        gap: '18px',
    },
    notification: {
        border: 'none',
        background: '#f3f4f6',
        borderRadius: '50%',
        width: '40px',
        height: '40px',
        cursor: 'pointer',
        fontSize: '18px',
    },
    profile: {
        display: 'flex',
        alignItems: 'center',
        gap: '10px',
        fontSize: '13px',
        color: '#111827',
        background: 'transparent',
        border: 'none',
        cursor: 'pointer',
        textAlign: 'left',
    },
    avatar: {
        width: '38px',
        height: '38px',
        borderRadius: '50%',
        background: '#dbeafe',
        color: '#1d4ed8',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        fontWeight: 700,
        flexShrink: 0,
    },
    role: {
        margin: '4px 0 0',
        color: '#6b7280',
        fontSize: '12px',
    },
    logout: {
        padding: '10px 18px',
        background: '#dc2626',
        color: '#ffffff',
        border: 'none',
        borderRadius: '7px',
        cursor: 'pointer',
        fontWeight: 600,
    },
};
