
interface SidebarProps {
    activeMenu: string;
    onMenuChange: (menu: string) => void;
}

const menuItems = [
    { name: 'Dashboard', icon: '🏠' },
    { name: 'School Management', icon: '🏫' },
    { name: 'Subscription Management', icon: '💳' },
    { name: 'Payment Management', icon: '💰' },
    { name: 'Platform Settings', icon: '⚙️' },
];

export default function Sidebar({
    activeMenu,
    onMenuChange,
}: SidebarProps) {
    return (
        <aside style={styles.sidebar}>
            <div style={styles.logo}>
                <h2>RamyaEdu</h2>
                <p>Super Admin Panel</p>
            </div>

            <div style={styles.menuLabel}>MAIN MENU</div>

            <nav>
                {menuItems.map((item) => (
                    <button
                        key={item.name}
                        onClick={() => onMenuChange(item.name)}
                        style={{
                            ...styles.menuItem,
                            ...(activeMenu === item.name
                                ? styles.activeMenu
                                : {}),
                        }}
                    >
                        <span>{item.icon}</span>
                        <span>{item.name}</span>
                    </button>
                ))}
            </nav>

            <button
                onClick={() => onMenuChange('Admin Profile')}
                style={{
                    ...styles.footer,
                    ...(activeMenu === 'Admin Profile'
                        ? styles.activeProfile
                        : {}),
                }}
                title="Open Admin Profile"
            >
                <div style={styles.avatar}>SA</div>
                <div style={styles.profileText}>
                    <strong>Super Admin</strong>
                    <p>Admin Profile</p>
                </div>
                <span style={styles.arrow}>›</span>
            </button>
        </aside>
    );
}

const styles: Record<string, React.CSSProperties> = {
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
};
