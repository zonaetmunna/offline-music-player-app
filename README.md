# Ondule

Ondule is an offline music player for Android. It plays the songs already saved on your phone: no streaming service, no account, no internet needed. It has playlists, favourites, a queue you can reorder, background playback with lock-screen controls, and synced lyrics that scroll with the song.

**Download:** [offline-music-player-app-zonaetmunna.vercel.app](https://offline-music-player-app-zonaetmunna.vercel.app/), a signed APK for Android 7.0 and newer. How the APK and the page are built and hosted: [docs/deployment.md](docs/deployment.md).

## Where this came from (v1 and v2)

- **v1.0.0** (git tag) is an Expo / React Native app that was based on someone else's open-source project, [itsOwn3r/rn-music-player](https://github.com/itsOwn3r/rn-music-player). It is kept in the history for reference and credit only.
- **v2** (`main` and the `v2` branch) is a from-scratch rewrite in Flutter. Nothing was copied or ported from v1: not the code, structure, names, strings or design. The original README was read only to understand the feature scope (local library, playlists, lock-screen controls, LRCLIB lyrics). The name, visual identity, architecture and every line of code here are new.

| Version | What it is |
| --- | --- |
| `v1.0.0` (tag) | Expo / React Native app from another author, kept for reference |
| `main`, `v2` (branch) | Ondule: original Flutter rewrite (this code) |

## Features

- **Library**: songs, albums and artists read from Android's MediaStore, with artwork. Search ignores case and accents; sort songs by title, artist, album, recently added or length.
- **Playback**: background play, media notification, lock-screen and headset controls, pause when headphones are unplugged.
- **Queue**: play next, add to queue, drag to reorder, remove, jump to any song. Shuffle, repeat all, repeat one, seek.
- **Resume**: the last queue, song and position come back when you reopen the app.
- **Now Playing**: large artwork, colours taken from the artwork, a seek bar that ripples while music plays, mini player, queue sheet.
- **Favourites and playlists**: create, rename, delete, add and remove songs, drag to reorder. Stored in a local SQLite database with versioned migrations.
- **Synced lyrics**: reads a `.lrc` file next to the song, or lyrics embedded in the file's tags. If there are none, one tap looks them up on [LRCLIB](https://lrclib.net) and saves the answer on the phone. The line being sung is highlighted; tap any line to seek there. Plain (untimed) lyrics are shown as text.
- **Settings**: theme (system, light, dark), rescan library, clear lyrics cache, version and open-source licences.
- **Permissions**: a friendly explainer before asking for audio access (`READ_MEDIA_AUDIO` on Android 13+, `READ_EXTERNAL_STORAGE` before), and a path to system settings if access was blocked.
- **Accessibility**: screen-reader labels on every control, 48 dp tap targets, reduced-motion support (no wave animation or auto-scroll animation when the system asks for less motion).

## Stack

| Area | Choice |
| --- | --- |
| App | Flutter 3.50 (stable), Dart 3.14, Material 3 via `material_ui` |
| State and DI | Riverpod 3 (`flutter_riverpod`), no code generation |
| Audio | `just_audio` (decoding) + `audio_service` (media session, notification) + `audio_session` |
| Library | a small Kotlin MediaStore channel (`MediaStoreChannel.kt`), so only the audio permission is needed |
| Storage | `sqflite` (playlists, favourites, lyrics cache), `shared_preferences` (theme, resume point) |
| Lyrics | own LRC parser, `audio_metadata_reader` (embedded tags), `http` (LRCLIB) |
| Platform | `permission_handler`, `device_info_plus`, `path_provider`, `package_info_plus` |
| Quality | `very_good_analysis` (strict lints), `flutter_test`, `sqflite_common_ffi` for in-memory DB tests |
| Download page | plain HTML/CSS/JS in `site/`, hosted on Vercel |

## Architecture

Feature folders, each split into four layers:

```
lib/
  main.dart               entry point
  app/                    MaterialApp, home shell, theme, bootstrap (composition root)
  core/                   database + migrations, key/value store, formatting, shared widgets
  features/
    library/              MediaStore songs, albums, artists, search, sort
    player/               queue rules, audio handler, mini player, Now Playing, queue sheet
    lyrics/               LRC parser, sync logic, LRCLIB client, cache, lyrics view
    collections/          playlists and favourites
    permission/           audio permission gate
    settings/             theme, rescan, cache, about
      domain/             entities, pure logic, repository interfaces (no Flutter plugins)
      data/               implementations: plugins, SQLite, HTTP
      application/        Riverpod providers and notifiers
      presentation/       screens and widgets
```

`app/bootstrap.dart` builds the real implementations once and passes them to Riverpod as overrides. Everything else depends on interfaces, so tests swap in fakes with one list of overrides. Details: [docs/architecture.md](docs/architecture.md).

## Run it

You need Flutter (stable), Android SDK and JDK 17. Then:

```bash
git clone https://github.com/zonaetmunna/offline-music-player-app.git
cd offline-music-player-app
git checkout v2
flutter pub get
flutter run            # with an emulator running or a phone connected
```

To have something to play on an emulator, drag a few MP3 files onto the emulator window (they land in Downloads), then use **Settings → Rescan library**. Full steps, including a real phone: [docs/how-to-run.md](docs/how-to-run.md).

## Test

```bash
flutter analyze                                   # strict lints, must be clean
dart format --output=none --set-exit-if-changed . # formatting
flutter test                                      # unit + widget tests
```

Unit tests cover the LRC parser, lyrics sync, queue/shuffle/repeat rules, resume logic, sorting and search, library grouping, the playlist repository and migrations against an in-memory SQLite database, the lyrics repository, and the LRCLIB client with a mocked HTTP client. Widget tests cover the library list, empty and permission states, Now Playing controls and queue sheet, the lyrics view and playlist creation.

## Build a release APK

```bash
flutter build apk --release
```

Without signing variables this is signed with the debug key, which is fine for trying it out. For a real release, set these before building (CI does this from secrets):

```bash
export ANDROID_KEYSTORE_FILE=/path/to/release.jks
export ANDROID_KEYSTORE_PASSWORD=...
export ANDROID_KEY_ALIAS=...
export ANDROID_KEY_PASSWORD=...
flutter build apk --release
```

The APK is at `build/app/outputs/flutter-apk/app-release.apk`. Version name and code come from `version:` in `pubspec.yaml`. Minimum Android version is 7.0 (API 24).

CI: `.github/workflows/ci.yml` runs analyze, format and tests on every push. `.github/workflows/android-apk.yml` builds one signed universal APK on demand or when an `app-v*` tag is pushed, verifies it is not debug-signed, and on tags publishes it plus `latest.json` to Vercel Blob for the download page in `site/`.

## Environment variables

The app itself has none. CI uses a few secrets; names are listed in [docs/environment.md](docs/environment.md).

## Known limits

- Android only. iOS is not set up.
- On Android 13 and newer, apps can only read audio files from shared storage, so a `.lrc` file next to a song may not be readable there. Embedded lyrics and the LRCLIB lookup still work.
- "Rescan" re-reads Android's media index. Files copied by USB are normally indexed by Android within seconds; if a song does not show up, reboot or open it once in the Files app.
