
import {
    createCipheriv,
    createDecipheriv,
    randomBytes,
} from 'crypto';

const getEncryptionKey = (): Buffer => {
    const key = process.env.GOOGLE_TOKEN_ENCRYPTION_KEY;

    if (!key || !/^[a-fA-F0-9]{64}$/.test(key)) {
        throw new Error(
            'GOOGLE_TOKEN_ENCRYPTION_KEY must be a valid 32-byte hex key.'
        );
    }

    return Buffer.from(key, 'hex');
};

export interface EncryptedToken {
    encrypted: string;
    iv: string;
    authTag: string;
}

export const encryptGoogleToken = (
    plainText: string
): EncryptedToken => {
    const key = getEncryptionKey();
    const iv = randomBytes(12);

    const cipher = createCipheriv(
        'aes-256-gcm',
        key,
        iv
    );

    let encrypted = cipher.update(plainText, 'utf8', 'base64');
    encrypted += cipher.final('base64');

    return {
        encrypted,
        iv: iv.toString('base64'),
        authTag: cipher.getAuthTag().toString('base64'),
    };
};

export const decryptGoogleToken = (
    token: EncryptedToken
): string => {
    const key = getEncryptionKey();

    const decipher = createDecipheriv(
        'aes-256-gcm',
        key,
        Buffer.from(token.iv, 'base64')
    );

    decipher.setAuthTag(
        Buffer.from(token.authTag, 'base64')
    );

    let decrypted = decipher.update(
        token.encrypted,
        'base64',
        'utf8'
    );

    decrypted += decipher.final('utf8');

    return decrypted;
};
