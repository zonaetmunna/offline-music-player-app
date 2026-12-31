# How to run Ondule

## What you need

- Flutter, stable channel (3.50 or newer). Check with `flutter --version`.
- Android SDK with a platform and build tools (Android Studio installs these), and JDK 17.
- An Android emulator, or an Android phone running 7.0 or newer with USB debugging on.

Run `flutter doctor` and fix anything it marks for Android.

## First run

```bash
git clone https://github.com/zonaetmunna/offline-music-player-app.git
cd offline-music-player-app
git checkout v2
flutter pub get
flutter devices          # your emulator or phone should be listed
flutter run
```

The first build downloads Gradle and Android dependencies and can take several minutes.

## Getting music onto the device

**Emulator**: drag MP3, M4A, FLAC or OGG files onto the emulator window. They are copied to the Downloads folder. Or use `adb push song.mp3 /sdcard/Music/`.

**Phone**: copy files into the Music or Download folder over USB, or download them on the phone.

Then open Ondule, allow access to music, and if the songs are not there yet go to **Settings → Rescan library**.

To try synced lyrics without the internet, put a `.lrc` file with the same name next to a song (for example `Harbour Lights.mp3` and `Harbour Lights.lrc`). On Android 13+ the system may hide `.lrc` files from apps; embedded lyrics and the LRCLIB lookup work everywhere.

## Checks

```bash
flutter analyze
dart format --output=none --set-exit-if-changed .
flutter test
```

## Debug and release builds

```bash
flutter build apk --debug      # build/app/outputs/flutter-apk/app-debug.apk
flutter build apk --release    # debug-signed unless the signing variables are set
```

Release signing reads `ANDROID_KEYSTORE_FILE`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` from the environment (see `android/app/build.gradle.kts`). Never commit a keystore; `.gitignore` excludes `*.jks`, `*.keystore` and `key.properties`.

## Download page

The marketing and download page is static. To preview it:

```bash
cd site
python3 -m http.server 8000
# open http://localhost:8000
```

Without a published release it shows "Download coming soon". Set the two constants in `site/release.js` once the Blob store and page URL exist, and add a `qr.svg` that points at the page URL.
