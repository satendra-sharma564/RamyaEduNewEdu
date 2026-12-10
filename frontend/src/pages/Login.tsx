
import { useState } from 'react';
import { signInWithEmailAndPassword } from 'firebase/auth';
import { auth } from '../firebase';

interface LoginProps {
    onLoginSuccess: (role: string) => void;
}

const API_URL =
    import.meta.env.VITE_API_BASE_URL || 'http://localhost:5000';

export default function Login({ onLoginSuccess }: LoginProps) {
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    const [loading, setLoading] = useState(false);
    const [message, setMessage] = useState('');

    const handleLogin = async (e: React.FormEvent<HTMLFormElement>) => {
        e.preventDefault();
        setMessage('');
        setLoading(true);

        try {
            const credential = await signInWithEmailAndPassword(
                auth,
                email.trim(),
                password
            );

            const token = await credential.user.getIdToken(true);

            const response = await fetch(`${API_URL}/api/auth/me`, {
                headers: {
                    Authorization: `Bearer ${token}`,
                },
            });

            const data = await response.json();

            if (!response.ok) {
                throw new Error(data.message || 'Authentication failed');
            }

            const role = data.user?.role;

            if (role === 'super_admin') {
                const dashboardResponse = await fetch(
                    `${API_URL}/api/super-admin/dashboard`,
                    {
                        headers: {
                            Authorization: `Bearer ${token}`,
                        },
                    }
                );

                const dashboardData = await dashboardResponse.json();

                if (!dashboardResponse.ok) {
                    throw new Error(
                        dashboardData.message || 'Super Admin access denied'
                    );
                }

                console.log('Super Admin Dashboard:', dashboardData);
            } else if (role === 'school_admin') {
                console.log('School Admin authenticated:', data.user);
            } else {
                throw new Error(
                    'This account does not have permission to access this web portal.'
                );
            }

            setMessage('Login successful!');
            onLoginSuccess(role);
        } catch (error) {
            const errorMessage =
                error instanceof Error ? error.message : 'Login failed';

            setMessage(errorMessage);
            console.error('Login Error:', error);
        } finally {
            setLoading(false);
        }
    };

    return (
        <div style={styles.container}>
            <form onSubmit={handleLogin} style={styles.card}>
                <h1 style={styles.title}>RamyaEdu</h1>
                <p style={styles.subtitle}>School Management System</p>

                <label style={styles.label}>Email Address</label>
                <input
                    type="email"
                    placeholder="Enter your email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    required
                    style={styles.input}
                />

                <label style={styles.label}>Password</label>
                <input
                    type="password"
                    placeholder="Enter your password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    required
                    style={styles.input}
                />

                <button type="submit" disabled={loading} style={styles.button}>
                    {loading ? 'Please wait...' : 'Login'}
                </button>

                {message && <p style={styles.message}>{message}</p>}
            </form>
        </div>
    );
}

const styles: Record<string, React.CSSProperties> = {
    container: {
        minHeight: '100vh',
        display: 'flex',
        justifyContent: 'center',
        alignItems: 'center',
        background: '#f1f5f9',
        padding: '20px',
    },
    card: {
        width: '100%',
        maxWidth: '400px',
        padding: '32px',
        background: '#ffffff',
        borderRadius: '12px',
        boxShadow: '0 8px 30px rgba(0,0,0,0.08)',
        display: 'flex',
        flexDirection: 'column',
    },
    title: {
        textAlign: 'center',
        color: '#1d4ed8',
        marginBottom: '4px',
    },
    subtitle: {
        textAlign: 'center',
        color: '#64748b',
        marginBottom: '28px',
    },
    label: {
        marginBottom: '7px',
        fontWeight: 600,
    },
    input: {
        padding: '12px',
        border: '1px solid #cbd5e1',
        borderRadius: '7px',
        marginBottom: '18px',
        fontSize: '15px',
    },
    button: {
        padding: '13px',
        background: '#2563eb',
        color: '#ffffff',
        border: 'none',
        borderRadius: '7px',
        fontSize: '16px',
        fontWeight: 600,
        cursor: 'pointer',
    },
    message: {
        marginTop: '18px',
        textAlign: 'center',
        color: '#166534',
        overflowWrap: 'anywhere',
    },
};
