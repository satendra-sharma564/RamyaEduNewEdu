
import { useCallback, useEffect, useState } from 'react';
import { auth } from '../firebase';

const API_URL =
    import.meta.env.VITE_API_BASE_URL || 'http://localhost:5000';

type AssetType = 'logo' | 'banner';

interface BrandingAsset {
    type: AssetType;
    fileId: string;
    name: string | null;
    mimeType: string | null;
    uploadedAt?: string | null;
}

interface BrandingResponse {
    logo: BrandingAsset | null;
    banner: BrandingAsset | null;
}

export default function SchoolBranding() {
    const [assets, setAssets] = useState<BrandingResponse>({
        logo: null,
        banner: null,
    });

    const [previews, setPreviews] = useState<
        Record<AssetType, string | null>
    >({
        logo: null,
        banner: null,
    });

    const [loading, setLoading] = useState(true);
    const [uploading, setUploading] = useState<AssetType | null>(null);
    const [message, setMessage] = useState('');
    const [error, setError] = useState(false);

    const getToken = async () => {
        const user = auth.currentUser;

        if (!user) {
            throw new Error('Please login again.');
        }

        return user.getIdToken();
    };

    const loadBranding = useCallback(async () => {
        const newPreviews: Record<AssetType, string | null> = {
            logo: null,
            banner: null,
        };

        try {
            setLoading(true);
            setMessage('');
            setError(false);

            const token = await getToken();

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

            const loadedAssets: BrandingResponse = {
                logo: data.assets?.logo || null,
                banner: data.assets?.banner || null,
            };

            setAssets(loadedAssets);

            for (const type of ['logo', 'banner'] as AssetType[]) {
                const asset = loadedAssets[type];

                if (!asset?.fileId) {
                    continue;
                }

                const imageResponse = await fetch(
                    `${API_URL}/api/google-drive/assets/${type}/${encodeURIComponent(asset.fileId)}`,
                    {
                        headers: {
                            Authorization: `Bearer ${token}`,
                        },
                    }
                );

                if (!imageResponse.ok) {
                    throw new Error(`Unable to load ${type} preview`);
                }

                const imageBlob = await imageResponse.blob();
                newPreviews[type] = URL.createObjectURL(imageBlob);
            }

            setPreviews((previous) => {
                Object.values(previous).forEach((url) => {
                    if (url) URL.revokeObjectURL(url);
                });

                return newPreviews;
            });
        } catch (err) {
            Object.values(newPreviews).forEach((url) => {
                if (url) URL.revokeObjectURL(url);
            });

            console.error('Branding load error:', err);

            setError(true);
            setMessage(
                err instanceof Error
                    ? err.message
                    : 'Unable to load school branding'
            );
        } finally {
            setLoading(false);
        }
    }, []);

    useEffect(() => {
        void loadBranding();

        return () => {
            Object.values(previews).forEach((url) => {
                if (url) URL.revokeObjectURL(url);
            });
        };
    }, [loadBranding]);

    const handleUpload = async (
        type: AssetType,
        file?: File
    ) => {
        if (!file) return;

        const allowedTypes = [
            'image/jpeg',
            'image/png',
            'image/webp',
        ];

        if (!allowedTypes.includes(file.type)) {
            setError(true);
            setMessage('Only JPG, PNG and WEBP images are allowed.');
            return;
        }

        if (file.size > 5 * 1024 * 1024) {
            setError(true);
            setMessage('Image size must be less than 5 MB.');
            return;
        }

        try {
            setUploading(type);
            setMessage('');
            setError(false);

            const token = await getToken();
            const formData = new FormData();

            formData.append('file', file);

            const response = await fetch(
                `${API_URL}/api/google-drive/branding/${type}`,
                {
                    method: 'POST',
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                    body: formData,
                }
            );

            const data = await response.json();

            if (!response.ok || !data.success) {
                throw new Error(
                    data.message || `Unable to upload ${type}`
                );
            }

            setMessage(data.message || `${type} uploaded successfully.`);
            setError(false);

            await loadBranding();
        } catch (err) {
            console.error(`${type} upload error:`, err);

            setError(true);
            setMessage(
                err instanceof Error
                    ? err.message
                    : `Unable to upload ${type}`
            );
        } finally {
            setUploading(null);
        }
    };

    const renderAssetCard = (type: AssetType) => {
        const isLogo = type === 'logo';
        const asset = assets[type];

        return (
            <div style={styles.card}>
                <h3 style={styles.cardTitle}>
                    {isLogo ? 'School Logo' : 'School Banner'}
                </h3>

                <p style={styles.description}>
                    {isLogo
                        ? 'Upload your school logo for dashboards and documents.'
                        : 'Upload your school banner for the school dashboard.'}
                </p>

                <div
                    style={{
                        ...styles.preview,
                        height: isLogo ? 190 : 180,
                    }}
                >
                    {previews[type] ? (
                        <img
                            src={previews[type] || ''}
                            alt={`School ${type}`}
                            style={{
                                maxWidth: '100%',
                                maxHeight: '100%',
                                objectFit: 'contain',
                            }}
                        />
                    ) : (
                        <span style={styles.placeholder}>
                            {loading ? 'Loading image...' : `No ${type} uploaded`}
                        </span>
                    )}
                </div>

                {asset && (
                    <p style={styles.fileName}>
                        Current file: {asset.name || asset.fileId}
                    </p>
                )}

                <label style={styles.uploadButton}>
                    {uploading === type
                        ? 'Uploading...'
                        : asset
                            ? `Replace ${isLogo ? 'Logo' : 'Banner'}`
                            : `Upload ${isLogo ? 'Logo' : 'Banner'}`}

                    <input
                        type="file"
                        accept="image/jpeg,image/png,image/webp"
                        hidden
                        disabled={uploading !== null || loading}
                        onChange={(event) => {
                            const file = event.target.files?.[0];
                            void handleUpload(type, file);
                            event.target.value = '';
                        }}
                    />
                </label>

                <p style={styles.hint}>
                    JPG, PNG or WEBP · Maximum 5 MB
                </p>
            </div>
        );
    };

    return (
        <div style={styles.container}>
            <div style={styles.header}>
                <div>
                    <h2 style={styles.heading}>School Branding</h2>
                    <p style={styles.description}>
                        Manage your school's logo and banner.
                        Images are stored in your connected Google Drive.
                    </p>
                </div>

                <button
                    style={styles.refreshButton}
                    onClick={() => void loadBranding()}
                    disabled={loading || uploading !== null}
                >
                    Refresh
                </button>
            </div>

            {message && (
                <div
                    style={error ? styles.errorMessage : styles.successMessage}
                >
                    {message}
                </div>
            )}

            {loading && (
                <p style={styles.loadingText}>
                    Loading school branding...
                </p>
            )}

            <div style={styles.grid}>
                {renderAssetCard('logo')}
                {renderAssetCard('banner')}
            </div>
        </div>
    );
}

const styles: Record<string, React.CSSProperties> = {
    container: {
        width: '100%',
    },
    header: {
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        flexWrap: 'wrap',
        gap: '16px',
        marginBottom: '24px',
    },
    heading: {
        margin: 0,
        color: '#111827',
        fontSize: '24px',
    },
    description: {
        color: '#64748b',
        fontSize: '14px',
        lineHeight: 1.6,
    },
    grid: {
        display: 'grid',
        gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))',
        gap: '22px',
        width: '100%',
    },
    card: {
        background: '#ffffff',
        border: '1px solid #e5e7eb',
        borderRadius: '12px',
        padding: '22px',
        boxShadow: '0 2px 10px rgba(0,0,0,0.04)',
        minWidth: 0,
    },
    cardTitle: {
        margin: '0 0 8px',
        color: '#111827',
        fontSize: '19px',
    },
    preview: {
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        width: '100%',
        margin: '18px 0',
        padding: '12px',
        boxSizing: 'border-box',
        background: '#f8fafc',
        border: '1px dashed #cbd5e1',
        borderRadius: '9px',
        overflow: 'hidden',
    },
    placeholder: {
        color: '#94a3b8',
        fontSize: '14px',
    },
    fileName: {
        color: '#475569',
        fontSize: '12px',
        overflowWrap: 'anywhere',
    },
    uploadButton: {
        display: 'inline-block',
        padding: '12px 18px',
        background: '#2563eb',
        color: '#ffffff',
        borderRadius: '7px',
        cursor: 'pointer',
        fontWeight: 600,
        fontSize: '14px',
    },
    hint: {
        color: '#94a3b8',
        fontSize: '12px',
        marginTop: '12px',
    },
    refreshButton: {
        padding: '10px 18px',
        border: '1px solid #cbd5e1',
        borderRadius: '7px',
        background: '#ffffff',
        cursor: 'pointer',
        color: '#334155',
    },
    loadingText: {
        color: '#64748b',
        fontSize: '14px',
    },
    successMessage: {
        padding: '13px',
        marginBottom: '18px',
        background: '#dcfce7',
        color: '#166534',
        borderRadius: '7px',
    },
    errorMessage: {
        padding: '13px',
        marginBottom: '18px',
        background: '#fee2e2',
        color: '#991b1b',
        borderRadius: '7px',
        overflowWrap: 'anywhere',
    },
};
