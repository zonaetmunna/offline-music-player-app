# Environment

## App

Ondule has **no environment variables** and no API keys. LRCLIB needs no key.

## Local release signing (optional)

Read by `android/app/build.gradle.kts` when you run `flutter build apk --release`. If `ANDROID_KEYSTORE_FILE` is not set, the build is signed with the debug key.

| Variable | Meaning |
| --- | --- |
| `ANDROID_KEYSTORE_FILE` | Absolute path to the release keystore (`.jks`) |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Key alias inside the keystore |
| `ANDROID_KEY_PASSWORD` | Key password |

Keep the real values outside the repository. Never commit the keystore or a file with these values.

## CI secrets (GitHub Actions)

Used by `.github/workflows/android-apk.yml`. Names only; set the values in the repository's Actions secrets.

| Secret | Used for |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | The release keystore, base64-encoded; written to `$RUNNER_TEMP/release.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Key alias |
| `ANDROID_KEY_PASSWORD` | Key password |
| `BLOB_READ_WRITE_TOKEN` | Vercel Blob token used to upload the APK and `latest.json` (tag builds only) |

## Download page constants

Not secrets, but they must be set before the page is useful. Both live in `site/release.js`:

| Constant | Value |
| --- | --- |
| `LATEST_JSON_URL` | Public URL of `latest.json` in the Vercel Blob store |
| `PAGE_URL` | Public URL of the download page (the QR code `site/qr.svg` must point here) |
