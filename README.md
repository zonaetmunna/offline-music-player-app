# Offline Music Player

What it is: an Android-first music player (Expo / React Native) for songs stored on the phone, with playlists, favorites, lock-screen controls and synced lyrics.

![photo_2025-11-13_13-49-59](https://github.com/user-attachments/assets/4a8f8363-4798-46e7-a7b6-6b5c510debeb)

## Purpose

Play your own music files without a streaming service or internet: scan the phone's library, build playlists, edit song info and lyrics, and control playback from the notification and lock screen. Lyrics can be fetched once from LRCLIB and then stay on the device.

## Status

Active. Not published to a store.

- Authorship needs checking. The code looks like it comes from the open-source project [itsOwn3r/rn-music-player](https://github.com/itsOwn3r/rn-music-player): the README links to it, the Android package id is `com.own3r.player`, and the whole app arrived in one first commit. There is no LICENSE file here. Check the original license and give credit before showing this as your own work.
- Features listed below are from the code and the original README; not re-tested in this check.
- Needs a development build (it uses `react-native-track-player`, a native module). It does not run in Expo Go.
- The `reset-project` script points to `scripts/reset-project.js`, which does not exist.
- No tests, no lockfile (use npm), no CI.

## Stack

Expo SDK 53, React Native 0.79, Expo Router, TypeScript, react-native-track-player, Zustand (persisted with AsyncStorage), expo-sqlite, expo-media-library, NativeWind, sonner-native, Biome. Lyrics: LRCLIB public API (no key).

## Folder structure

```
app/                Expo Router screens: tabs (songs, artists, favorites, playlists, profile),
                    Playing, Queue, album, edit, info, lyrics (edit, sync), settings, modals
components/         player controls, floating player, lists, buttons
tools/              library scan, metadata, lyrics fetch/parse, downloads (SAF), sqlite db, Zustand stores
service.ts          track-player background service (lock screen and notification controls)
hooks/ constants/   player background hook, i18n, tokens, layouts
app.json, eas.json  Expo and EAS build config
```

## Prerequisites

- Node.js 18+ (20 LTS recommended) and npm.
- Android Studio with the Android SDK and an emulator, or a real Android phone with USB debugging. (iOS needs a Mac with Xcode; the app is built and tested for Android.)
- JDK 17 (for Gradle builds).
- Optional: an Expo account and `eas-cli` for cloud builds (`eas.json` has development, preview and production profiles).

## Setup and run

```bash
git clone https://github.com/zonaetmunna/offline-music-player-app.git
cd offline-music-player-app
npm install
npm run android          # expo run:android: builds the dev client and installs it
npm start                # later runs: start Metro for the installed dev client
```

Allow the media / audio permission on first start so it can read your songs. Full steps: [docs/how-to-run.md](docs/how-to-run.md).

## Environment variables

None.

## Lint

```bash
npm run lint             # expo lint
npm run biome:check      # Biome check
```

---

## 🚀 Features

### 🎧 Core Player

- **Play, Pause, Skip, and Seek** between songs.
- **Notification Bar and Lock Screen support** control the music.
- **Queue system** — automatically manages upcoming and previous tracks.
- **Shuffle & Repeat modes** (`off`, `all`, `one`).
- **Volume Control** with smooth adjustments.
- **Persistent playback state** using `zustand/persist` and `AsyncStorage`.
- **Server player!** check out [Local Sever Player Branch](https://github.com/itsOwn3r/rn-music-player/tree/local-server-player-rntp).
  
![photo_2025-11-13_13-49-52](https://github.com/user-attachments/assets/77769611-b725-4810-a5cc-c20f8a456025)

---

### 🎵 Library & Playlists

- Automatically loads your **local song library**.
- **Adds new songs** with metadata like artist, album, and year automatically.
- **Incremental play counts** — track your listening habits.
- **Favorites system** — mark songs you love.
- **Custom playlists** — create, edit, and remove playlists easily.

---

### 🖼️ Song Details & Metadata

- Edit **song info** (title, artist, album, year) right from the app.
- Each song supports custom **cover art** and **lyrics**.
- Shows tracks of **album**.

---

### ✍️ Lyrics & Synced Lyrics

- Fetches lyrics from [LRC-LIB](https://lrclib.net/) API.
- Add or edit lyrics and **synced lyrics**.
- Syncing plain lyrics to **synced lyrics**.
- Can show or hide Lyrics.
- Changes automatically persist across sessions.

---

### 💾 Download Manager

- **Download songs** with a system-native file picker via `Storage Access Framework`.
- Automatically saves to your **Downloads playlist**.
- Safely updates song paths and metadata after download.

---

### 🔁 Queue & Navigation

- Dynamic queue management — add, remove, and clear queued songs.
- Supports **context-based queues** (library, search results, or playlists).
- Smart logic for **next/previous** navigation depending on shuffle/repeat mode.

---

### 🧩 Additional Highlights

- Real-time position tracking with `TrackPlayer`.
- **Smart resume** when reopening the app — playback continues where you left off.
- Smooth transitions between songs.
- In-app toasts (via `sonner-native`) for instant feedback on user actions.

---

## 🏗️ Production Build (Release APK)

1. Run this command to generate the `android` folder:

   ```bash
    npx expo prebuild --clean
   ```

2. Generate a new signing key:
   ```bash
    keytool -genkeypair -v -storetype PKCS12 -keystore my-release-key.keystore -alias my-key-alias -keyalg RSA -keysize 2048 -validity 10000
   ```
3. copy the generated file to: `android/app/my-release-key.keystore`
4. edit `signingConfigs` and then `buildTypes` in `android\app\build.gradle`:

   ```bash
    signingConfigs {
            release {
                storeFile file('my-release-key.keystore')
                storePassword 'yourpassword'
                keyAlias 'my-key-alias'
                keyPassword 'yourpassword'
            }
    }
   ```

   ```bash
    buildTypes {
            release {
                signingConfig signingConfigs.release
                minifyEnabled false
                shrinkResources false
                proguardFiles getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro"
            }
    }
   ```

5. ```bash
    npx expo export --platform android
   ```
6. ```bash
    cd android
   ```
7.

```bash
    ./gradlew clean
```

8.

```bash
    ./gradlew assembleRelease
```

- after successfull build, the output APK will be at `android/app/build/outputs/apk/release/app-release.apk`

---

### 🔧 Development Build (Debug APK)

A **development build** lets you test features quickly with live logs and the React Native debug menu enabled.

#### Steps:

Use this command and the APK file will be generated at `android/app/build/outputs/apk/debug/app-debug.apk`

```bash
npm install
npx expo prebuild
cd android
./gradlew clean
./gradlew assembleDebug
```

---

## 🛠️ Tech Stack

| Category            | Libraries                                                                                                |
| ------------------- | -------------------------------------------------------------------------------------------------------- |
| Framework           | [Expo](https://expo.dev)                                                                                 |
| State Management    | [Zustand](https://github.com/pmndrs/zustand)                                                             |
| Audio Playback      | [react-native-track-player](https://github.com/doublesymmetry/react-native-track-player)                 |
| Storage             | [AsyncStorage](https://github.com/react-native-async-storage/async-storage)                              |
| File Access         | [Storage Access Framework (SAF)](https://developer.android.com/guide/topics/providers/document-provider) |
| Toast Notifications | [sonner-native](https://github.com/emilkowalski/sonner)                                                  |

## Photos
 ![photo_2025-11-13_13-50-00](https://github.com/user-attachments/assets/c3a584f6-9fce-47ac-8f50-ba21807598f5)

  
 ![photo_2025-11-13_13-50-02](https://github.com/user-attachments/assets/e73fc05e-5929-4f1d-860f-616f736219b0)

  
 ![photo_2025-11-13_13-50-01](https://github.com/user-attachments/assets/7fa13164-5d65-48a6-9bb8-29f99ce5b0f4)




## Docs

- [docs/how-to-run.md](docs/how-to-run.md): full run and build steps, troubleshooting
