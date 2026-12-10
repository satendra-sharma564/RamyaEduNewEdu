
import { useCallback, useEffect, useState } from 'react';
import { auth } from '../firebase';

const API_URL =
    import.meta.env.VITE_API_BASE_URL || 'http://localhost:5000';

interface SchoolDocument {
    fileId: string;
    name: string;
    mimeType: string;
    size: string;
    uploadedAt: string | null;
}

const MAX_FILE_SIZE = 20 * 1024 * 1024;

const allowedExtensions = [
    '.pdf',
    '.doc',
    '.docx',
    '.xls',
    '.xlsx',
    '.ppt',
    '.pptx',
    '.txt',
    '.csv',
];

const formatFileSize = (bytes: number | string) => {
    const size = Number(bytes);

    if (!Number.isFinite(size) || size <= 0) return 'Unknown size';

    if (size < 1024) return `${size} B`;
    if (size < 1024 * 1024) return `${(size / 1024).toFixed(1)} KB`;

    return `${(size / (1024 * 1024)).toFixed(2)} MB`;
};

export default function SchoolDocuments() {
    const [documents, setDocuments] = useState<SchoolDocument[]>([]);
    const [loading, setLoading] = useState(true);
    const [uploading, setUploading] = useState(false);
    const [selectedFile, setSelectedFile] = useState<File | null>(null);
    const [message, setMessage] = useState('');
    const [isError, setIsError] = useState(false);
    const [deletingId, setDeletingId] = useState<string | null>(null);

    const getToken = async () => {
        const user = auth.currentUser;

        if (!user) {
            throw new Error('Please login again.');
        }

        return user.getIdToken();
    };

    const loadDocuments = useCallback(async () => {
        try {
            setLoading(true);
            const token = await getToken();

            const response = await fetch(
                `${API_URL}/api/google-drive/documents`,
                {
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                }
            );

            const data = await response.json();

            if (!response.ok || !data.success) {
                throw new Error(data.message || 'Unable to load documents');
            }

            setDocuments(data.documents || []);
        } catch (error) {
            console.error('Load documents error:', error);
            setIsError(true);
            setMessage(
                error instanceof Error
                    ? error.message
                    : 'Unable to load documents'
            );
        } finally {
            setLoading(false);
        }
    }, []);

    useEffect(() => {
        void loadDocuments();
    }, [loadDocuments]);

    const handleFileChange = (
        event: React.ChangeEvent<HTMLInputElement>
    ) => {
        const file = event.target.files?.[0] || null;

        setMessage('');
        setIsError(false);

        if (!file) {
            setSelectedFile(null);
            return;
        }

        const extension = file.name
            .substring(file.name.lastIndexOf('.'))
            .toLowerCase();

        if (!allowedExtensions.includes(extension)) {
            setIsError(true);
            setMessage('This file type is not supported.');
            setSelectedFile(null);
            event.target.value = '';
            return;
        }

        if (file.size > MAX_FILE_SIZE) {
            setIsError(true);
            setMessage('Maximum file size allowed is 20 MB.');
            setSelectedFile(null);
            event.target.value = '';
            return;
        }

        setSelectedFile(file);
    };

    const handleUpload = async () => {
        if (!selectedFile) {
            setIsError(true);
            setMessage('Please select a document first.');
            return;
        }

        try {
            setUploading(true);
            setMessage('');
            setIsError(false);

            const token = await getToken();
            const formData = new FormData();

            formData.append('file', selectedFile);

            const response = await fetch(
                `${API_URL}/api/google-drive/documents`,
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
                throw new Error(data.message || 'Document upload failed');
            }

            setMessage('Document uploaded successfully.');
            setSelectedFile(null);

            const input = document.getElementById(
                'school-document-file'
            ) as HTMLInputElement | null;

            if (input) input.value = '';

            await loadDocuments();
        } catch (error) {
            console.error('Document upload error:', error);
            setIsError(true);
            setMessage(
                error instanceof Error
                    ? error.message
                    : 'Document upload failed'
            );
        } finally {
            setUploading(false);
        }
    };

    const handleDownload = async (document: SchoolDocument) => {
        try {
            const token = await getToken();

            const response = await fetch(
                `${API_URL}/api/google-drive/documents/${encodeURIComponent(
                    document.fileId
                )}/download`,
                {
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                }
            );

            if (!response.ok) {
                const data = await response.json().catch(() => null);
                throw new Error(data?.message || 'Download failed');
            }

            const blob = await response.blob();
            const url = URL.createObjectURL(blob);

            const link = window.document.createElement('a');
            link.href = url;
            link.download = document.name;
            window.document.body.appendChild(link);
            link.click();
            link.remove();

            URL.revokeObjectURL(url);
        } catch (error) {
            console.error('Document download error:', error);
            setIsError(true);
            setMessage(
                error instanceof Error
                    ? error.message
                    : 'Document download failed'
            );
        }
    };

    const handleDelete = async (document: SchoolDocument) => {
        const confirmed = window.confirm(
            `Delete "${document.name}" from Google Drive? This action cannot be undone.`
        );

        if (!confirmed) return;

        try {
            setDeletingId(document.fileId);
            setMessage('');
            setIsError(false);

            const token = await getToken();

            const response = await fetch(
                `${API_URL}/api/google-drive/documents/${encodeURIComponent(
                    document.fileId
                )}`,
                {
                    method: 'DELETE',
                    headers: {
                        Authorization: `Bearer ${token}`,
                    },
                }
            );

            const data = await response.json();

            if (!response.ok || !data.success) {
                throw new Error(data.message || 'Document deletion failed');
            }

            setMessage('Document deleted successfully.');
            await loadDocuments();
        } catch (error) {
            console.error('Document delete error:', error);
            setIsError(true);
            setMessage(
                error instanceof Error
                    ? error.message
                    : 'Document deletion failed'
            );
        } finally {
            setDeletingId(null);
        }
    };

    return (
        <div style={styles.container}>
            <div style={styles.heading}>
                <div>
                    <h2 style={styles.title}>School Documents</h2>
                    <p style={styles.subtitle}>
                        Upload and manage your school's important documents.
                    </p>
                </div>

                <button
                    style={styles.refreshButton}
                    onClick={() => void loadDocuments()}
                    disabled={loading}
                >
                    ↻ Refresh
                </button>
            </div>

            <div style={styles.uploadCard}>
                <h3 style={styles.cardTitle}>Upload New Document</h3>

                <p style={styles.helpText}>
                    Supported: PDF, Word, Excel, PowerPoint, TXT and CSV.
                    Maximum size: 20 MB.
                </p>

                <div style={styles.uploadArea}>
                    <input
                        id="school-document-file"
                        type="file"
                        accept=".pdf,.doc,.docx,.xls,.xlsx,.ppt,.pptx,.txt,.csv"
                        onChange={handleFileChange}
                        style={styles.fileInput}
                        disabled={uploading}
                    />

                    {selectedFile && (
                        <p style={styles.selectedFile}>
                            Selected: {selectedFile.name}
                            {' '}({formatFileSize(selectedFile.size)})
                        </p>
                    )}

                    <button
                        style={{
                            ...styles.uploadButton,
                            opacity: uploading || !selectedFile ? 0.6 : 1,
                        }}
                        onClick={handleUpload}
                        disabled={uploading || !selectedFile}
                    >
                        {uploading ? 'Uploading...' : 'Upload Document'}
                    </button>
                </div>
            </div>

            {message && (
                <div
                    style={
                        isError
                            ? styles.errorMessage
                            : styles.successMessage
                    }
                >
                    {message}
                </div>
            )}

            <div style={styles.listCard}>
                <div style={styles.listHeading}>
                    <h3 style={styles.cardTitle}>Uploaded Documents</h3>
                    <span style={styles.count}>
                        {documents.length} Documents
                    </span>
                </div>

                {loading ? (
                    <p style={styles.emptyText}>Loading documents...</p>
                ) : documents.length === 0 ? (
                    <p style={styles.emptyText}>
                        No documents uploaded yet.
                    </p>
                ) : (
                    <div style={styles.tableWrapper}>
                        <table style={styles.table}>
                            <thead>
                                <tr>
                                    <th style={styles.th}>Document Name</th>
                                    <th style={styles.th}>File Size</th>
                                    <th style={styles.th}>Uploaded On</th>
                                    <th style={styles.th}>Actions</th>
                                </tr>
                            </thead>

                            <tbody>
                                {documents.map((document) => (
                                    <tr key={document.fileId}>
                                        <td style={styles.td}>
                                            <div style={styles.fileName}>
                                                <span>📄</span>
                                                {document.name}
                                            </div>
                                        </td>

                                        <td style={styles.td}>
                                            {formatFileSize(document.size)}
                                        </td>

                                        <td style={styles.td}>
                                            {document.uploadedAt
                                                ? new Date(
                                                    document.uploadedAt
                                                ).toLocaleDateString()
                                                : '—'}
                                        </td>

                                        <td style={styles.td}>
                                            <div style={styles.actions}>
                                                <button
                                                    style={styles.downloadButton}
                                                    onClick={() =>
                                                        void handleDownload(document)
                                                    }
                                                >
                                                    Download
                                                </button>

                                                <button
                                                    style={styles.deleteButton}
                                                    onClick={() =>
                                                        void handleDelete(document)
                                                    }
                                                    disabled={
                                                        deletingId === document.fileId
                                                    }
                                                >
                                                    {deletingId === document.fileId
                                                        ? 'Deleting...'
                                                        : 'Delete'}
                                                </button>
                                            </div>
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
    container: {
        width: '100%',
    },

    heading: {
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        gap: '15px',
        flexWrap: 'wrap',
        marginBottom: '22px',
    },

    title: {
        margin: 0,
        color: '#111827',
        fontSize: '23px',
    },

    subtitle: {
        margin: '7px 0 0',
        color: '#64748b',
        fontSize: '14px',
    },

    cardTitle: {
        margin: 0,
        color: '#111827',
        fontSize: '17px',
    },

    helpText: {
        color: '#64748b',
        fontSize: '13px',
        lineHeight: 1.6,
    },

    uploadCard: {
        background: '#ffffff',
        padding: '23px',
        borderRadius: '12px',
        border: '1px solid #e5e7eb',
        marginBottom: '22px',
    },

    uploadArea: {
        display: 'flex',
        flexWrap: 'wrap',
        alignItems: 'center',
        gap: '14px',
        marginTop: '18px',
    },

    fileInput: {
        maxWidth: '100%',
        padding: '10px',
        border: '1px solid #cbd5e1',
        borderRadius: '7px',
        background: '#f8fafc',
    },

    selectedFile: {
        color: '#334155',
        fontSize: '13px',
        overflowWrap: 'anywhere',
    },

    uploadButton: {
        padding: '11px 18px',
        background: '#2563eb',
        color: '#ffffff',
        border: 'none',
        borderRadius: '7px',
        fontWeight: 600,
        cursor: 'pointer',
    },

    refreshButton: {
        padding: '10px 16px',
        background: '#ffffff',
        border: '1px solid #cbd5e1',
        borderRadius: '7px',
        color: '#334155',
        cursor: 'pointer',
        fontWeight: 600,
    },

    listCard: {
        background: '#ffffff',
        padding: '23px',
        borderRadius: '12px',
        border: '1px solid #e5e7eb',
    },

    listHeading: {
        display: 'flex',
        justifyContent: 'space-between',
        alignItems: 'center',
        gap: '12px',
        marginBottom: '20px',
        flexWrap: 'wrap',
    },

    count: {
        background: '#eff6ff',
        color: '#1d4ed8',
        padding: '7px 12px',
        borderRadius: '20px',
        fontSize: '12px',
        fontWeight: 700,
    },

    tableWrapper: {
        width: '100%',
        overflowX: 'auto',
    },

    table: {
        width: '100%',
        borderCollapse: 'collapse',
        textAlign: 'left',
        fontSize: '13px',
    },

    th: {
        padding: '13px 12px',
        color: '#64748b',
        background: '#f8fafc',
        borderBottom: '1px solid #e5e7eb',
        whiteSpace: 'nowrap',
    },

    td: {
        padding: '14px 12px',
        color: '#334155',
        borderBottom: '1px solid #e5e7eb',
        verticalAlign: 'middle',
    },

    fileName: {
        display: 'flex',
        alignItems: 'center',
        gap: '9px',
        fontWeight: 600,
        overflowWrap: 'anywhere',
        minWidth: '150px',
    },

    actions: {
        display: 'flex',
        gap: '8px',
        flexWrap: 'wrap',
    },

    downloadButton: {
        padding: '7px 10px',
        background: '#eff6ff',
        color: '#1d4ed8',
        border: 'none',
        borderRadius: '5px',
        cursor: 'pointer',
        fontWeight: 600,
    },

    deleteButton: {
        padding: '7px 10px',
        background: '#fee2e2',
        color: '#b91c1c',
        border: 'none',
        borderRadius: '5px',
        cursor: 'pointer',
        fontWeight: 600,
    },

    emptyText: {
        padding: '25px 10px',
        color: '#64748b',
        textAlign: 'center',
        fontSize: '14px',
    },

    successMessage: {
        padding: '12px 15px',
        background: '#dcfce7',
        color: '#166534',
        borderRadius: '7px',
        marginBottom: '18px',
        fontSize: '14px',
    },

    errorMessage: {
        padding: '12px 15px',
        background: '#fee2e2',
        color: '#991b1b',
        borderRadius: '7px',
        marginBottom: '18px',
        fontSize: '14px',
    },
};
