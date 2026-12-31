# Deployment

Ondule has no server. A release is two things: a signed APK that people install, and a small download page that tells them where it is.

| Part | Where it runs | Why there |
| --- | --- | --- |
| Signed APK + `latest.json` | Vercel Blob, store `ondule-apk` (public, region sin1) | Free, public HTTPS file hosting with CORS. No app store account needed. |
| Download page (`site/`) | Vercel project `offline-music-player-app`, static, no build step | Free static hosting with headers from `vercel.json`, auto-deploys from `main`. |
| Build + signing | GitHub Actions, `.github/workflows/android-apk.yml` | Release keystore lives only in GitHub secrets; every APK is built the same way. |

Live page: https://offline-music-player-app-zonaetmunna.vercel.app/

```
 git tag app-v1.2.0 ──► GitHub Actions ──► flutter analyze + test
                                         └► flutter build apk --release (signed from secrets)
                                         └► apksigner check (fails on the debug key)
                                         └► publish-apk.mjs ──► Vercel Blob
                                                                 ├ releases/ondule-1.2.0.apk
                                                                 └ latest.json
 phone/browser ──► Vercel (site/) ──► fetches latest.json ──► download button, size, SHA-256
```

The page never needs a redeploy for a new APK: it reads `latest.json` in the browser (`site/release.js` holds its URL) and shows "Download coming soon" if the file is missing.

## Release a new version

1. Bump `version:` in `pubspec.yaml` (for example `1.2.0+3`; the part after `+` is the Android versionCode and must go up every release).
2. Commit and push to `main`.
3. Tag and push: `git tag app-v1.2.0 && git push origin app-v1.2.0`.
4. Check the run in GitHub Actions. When it passes, `latest.json` points at the new APK.
5. Install it on a phone or emulator from the page and check playback, lyrics and playlists.

To build without publishing, run the workflow by hand (Actions → Android APK → Run workflow). The APK is kept as a run artifact for 14 days.

## Secrets and who sets them

Set in GitHub → Settings → Secrets and variables → Actions by the repo owner. Real values are kept outside git, in the owner's env notes (`~/env-notes/offline-music-player-app.env`, keystore in `~/env-notes/keystores/`).

| Secret | What it is |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Release keystore (PKCS12, alias `ondule-release`), base64 encoded |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | `ondule-release` |
| `ANDROID_KEY_PASSWORD` | Key password |
| `BLOB_READ_WRITE_TOKEN` | Read/write token for the `ondule-apk` Blob store (Vercel → Storage → the store → `.env.local` tab) |

The Vercel project needs no environment variables.

Losing the keystore means existing installs cannot be updated (Android refuses an APK signed with a different key), so keep the backup.

## Rollback

- **APK:** old files stay in `releases/`. To point the page back, re-run the publish for the older tag (Actions → the old tag's run → Re-run), which rewrites `latest.json`. Phones that already updated must uninstall first only if the versionCode went down, so prefer shipping a fixed higher version.
- **Page:** Vercel → project → Deployments → pick the previous one → Promote to Production.

## Logs and checks

- Build and publish logs: GitHub Actions run for the tag.
- What is live: `curl https://qpfviswcxvqmoicc.public.blob.vercel-storage.com/latest.json`.
- Verify a download: `sha256sum ondule-1.0.0.apk` must match `sha256` in `latest.json`; `apksigner verify --print-certs` must show `CN=Ondule`.
- App crashes on a device: `adb logcat -b crash`.

## Limits

- Vercel Blob free tier: 1 GB storage and 10 GB transfer a month. One APK is about 55 MB, so roughly 180 downloads a month fit; delete old `releases/` files when space runs low.
- Vercel Hobby: personal, non-commercial use.
- Android 13+ can hide `.lrc` files from apps; embedded lyrics and the LRCLIB lookup still work.

## Test data

There is no seed: the app reads the phone's own music. For an emulator, push a few MP3s to `/sdcard/Music` and run Settings → Rescan library (see [how-to-run.md](how-to-run.md)).
