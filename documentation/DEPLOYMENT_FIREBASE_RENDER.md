# RamyaEdu Production Deployment Guide (Firebase Hosting + Render / Railway)

## 1. Deploy Backend API (`backend/`) on Render or Railway

This repository includes `render.yaml` (at repo root) and `backend/Dockerfile`.

### Required Environment Variables
Set these on Render / Railway Dashboard (never commit secrets to Git):
- `NODE_ENV=production`
- `PORT=10000` (Render default) or `5000` (Railway / Docker)
- `FRONTEND_URL=https://ramyaedu-f96fa.web.app,https://ramyaedu-f96fa.firebaseapp.com`
- `FIREBASE_PROJECT_ID=ramyaedu-f96fa`
- `FIREBASE_SERVICE_ACCOUNT_JSON` = Paste the full single-line JSON of your Firebase Admin service account (or upload secret file and set `GOOGLE_APPLICATION_CREDENTIALS`)
- `GOOGLE_CLIENT_ID` = Google Cloud OAuth 2.0 Client ID
- `GOOGLE_CLIENT_SECRET` = Google Cloud OAuth 2.0 Client Secret
- `GOOGLE_REDIRECT_URI=https://<your-backend-domain>/api/google-drive/oauth/callback`
- `GOOGLE_TOKEN_ENCRYPTION_KEY` = 64-character hex secret key (`32` bytes)

After deploy, verify health:
```text
https://<your-backend-domain>/api/health
```

---

## 2. Update Firebase Auth & Google OAuth Authorized Domains

1. **Firebase Console -> Authentication -> Settings -> Authorized domains:**
   - Ensure `ramyaedu-f96fa.web.app`, `ramyaedu-f96fa.firebaseapp.com`, and any custom domain are listed.
2. **Google Cloud Console -> APIs & Services -> Credentials:**
   - Add `https://<your-backend-domain>/api/google-drive/oauth/callback` under **Authorized redirect URIs**.
   - Publish OAuth consent screen to **Production** for live school accounts.

---

## 3. Build & Deploy Flutter Web to Firebase Hosting

This repository already configures `.firebaserc` (`default: ramyaedu-f96fa`) and `firebase.json` (`public: flutter_app/build/web`).

Run from `C:\Users\thinkpad\ramyaedu`:
```powershell
cd C:\Users\thinkpad\ramyaedu\flutter_app
flutter build web --release --dart-define=API_BASE_URL=https://<your-backend-domain>
cd C:\Users\thinkpad\ramyaedu
firebase deploy --only hosting
```

Live Web URLs:
- `https://ramyaedu-f96fa.web.app`
- `https://ramyaedu-f96fa.firebaseapp.com`

---

## 4. Build Android APK / Play Store Bundle for Live Backend

```powershell
cd C:\Users\thinkpad\ramyaedu\flutter_app
flutter build apk --release --dart-define=API_BASE_URL=https://<your-backend-domain>
# Or for Play Store:
flutter build appbundle --release --dart-define=API_BASE_URL=https://<your-backend-domain>
```
