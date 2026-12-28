# How to run

Last checked: 28 Dec 2026 (by reading the code; not run)

This app uses native modules (`react-native-track-player`), so it needs a development build. Expo Go will not work.

## 1. Tools

- Node.js 18+ (20 LTS recommended) and npm
- JDK 17
- Android Studio: Android SDK, platform tools, and an emulator (or a real phone with USB debugging on)
- Check: `adb devices` shows your phone or emulator

## 2. Install

```bash
git clone https://github.com/zonaetmunna/offline-music-player-app.git
cd offline-music-player-app
npm install
```

No `.env` is needed.

## 3. First run (build the dev client)

```bash
npm run android
```

This runs `expo run:android`: it creates the `android/` folder, builds a debug app, installs it, and starts Metro. The first build takes several minutes.

## 4. Later runs

```bash
npm start            # expo start --dev-client
```

Open the installed app on the phone or emulator. It connects to Metro.

## 5. Put music on the device

- Emulator: drag MP3 files onto the emulator window, or `adb push song.mp3 /sdcard/Music/`.
- Phone: copy files into the Music or Download folder.
- Allow the media permission when the app asks.

## 6. Build an APK

Debug APK:

```bash
npx expo prebuild
cd android && ./gradlew assembleDebug
# android/app/build/outputs/apk/debug/app-debug.apk
```

Release APK: see "Production Build (Release APK)" in the README (signing key steps). Or use EAS: `npx eas-cli build -p android --profile preview`.

## Troubleshooting

- "TrackPlayer is not a function" or a red screen about a native module: you opened it in Expo Go. Use the dev build from step 3.
- `SDK location not found`: set `ANDROID_HOME` (for example `export ANDROID_HOME=$HOME/Android/Sdk`).
- No songs show up: the media permission was denied. Allow it in Android settings > Apps > Music Player > Permissions.
- Lyrics not found: LRCLIB has no entry for that artist and title. Add lyrics by hand in the lyrics editor.
