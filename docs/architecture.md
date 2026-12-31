# Architecture

Ondule is a Flutter app organised by feature, with the same four layers inside each feature. Dependencies point inwards: presentation → application → domain ← data.

## Layers

| Layer | Contains | May import |
| --- | --- | --- |
| `domain/` | Entities (`Song`, `Playlist`, `LyricLine`), pure logic (`PlaybackQueue`, `parseLyrics`, `activeLineIndex`, `sortSongs`), repository interfaces | Dart and `flutter/foundation` only |
| `data/` | Implementations of the interfaces: MediaStore channel, the audio handler, SQLite, LRCLIB, shared preferences | domain, plugins |
| `application/` | Riverpod providers and notifiers that hold UI state and call the interfaces | domain |
| `presentation/` | Screens and widgets | application, domain |

## Composition root

`lib/app/bootstrap.dart` is the only file that creates concrete classes: it opens the database, starts `AudioService` with `OnduleAudioHandler`, and builds the MediaStore, lyrics and settings implementations. It returns a list of Riverpod overrides, and `main.dart` hands that list to `ProviderScope`.

Every dependency provider (for example `libraryRepositoryProvider`, `playerEngineProvider`) throws if it is not overridden. Tests use the same mechanism with fakes, see `test/helpers/pump_app.dart`.

## Features

### Library
`MediaStoreLibrary` asks a small native channel (`android/app/src/main/kotlin/.../MediaStoreChannel.kt`) for MediaStore rows and maps them to `Song` (`media_store_row.dart`), dropping non-music and clips shorter than 20 seconds. A custom channel is used because the maintained MediaStore plugins refuse to answer unless the app also holds photo (Android 13+) or write (older) permission, which a music player should not ask for. Artwork comes from `ContentResolver.loadThumbnail` on Android 10+ and from the album-art URI or embedded tags on 7–9. Albums and artists are derived from songs in pure Dart (`library_grouping.dart`), so they always agree with the song list. `MediaStoreArtwork` loads thumbnails with a small LRU cache. Search and sort are pure functions in `song_sort.dart` and are combined in `library_view_providers.dart`.

### Player
- `PlaybackQueue` (domain) is an immutable value with all queue rules: next/previous with repeat modes, shuffle that keeps the current song and can be undone, play next, append, remove, move.
- `PlayerEngine` (domain) is the interface the UI talks to.
- `OnduleAudioHandler` (data) implements it on top of `just_audio` and `audio_service`. It loads one song at a time and asks `PlaybackQueue` what comes next, so the rules are tested without audio. It publishes the queue and state to the media session (notification, lock screen, Bluetooth, Android Auto) and saves a resume point every 10 seconds while playing and on every pause or track change.
- `resumePlaybackProvider` restores that point once the library is loaded (`resolveSavedPlayback` drops songs that were deleted since).
- The Now Playing screen asks `artworkSchemeProvider` for a `ColorScheme` built from the artwork and animates to it with `AnimatedTheme`.

### Lyrics
`LyricsRepositoryImpl` looks in order at: a `.lrc` file next to the song, lyrics embedded in the tags, then the local cache. It only goes online when the user taps "Find lyrics online"; the LRCLIB answer is stored in the `lyrics_cache` table keyed by artist, title and length, so a rescan that changes MediaStore ids does not lose it. `parseLyrics` handles multiple time tags per line, 1–3 digit fractions, `[offset:]`, enhanced word tags and BOM/CRLF. `activeLineIndex` is a binary search so it is cheap on every position tick.

### Collections
`SqliteCollectionsRepository` stores playlists, their ordered songs and favourites. Playlist positions are kept dense (0..n-1) by rewriting a playlist's rows inside a transaction on every change; playlists are small, so this is simple and safe.

## Database migrations

`core/db/migrations.dart` is a map from schema version to SQL statements. `AppDatabase.open` runs every step from the current version to the latest, both on create and on upgrade. Version 1 created playlists and favourites; version 2 added `lyrics_cache`. To change the schema, add a new version: never edit a shipped step. `test/features/collections/sqlite_collections_repository_test.dart` checks that a v1 database upgrades with its data intact.

## Design system

`app/theme/` holds the palette (warm paper by day, plum night, ember accent) and the theme builder. Display text uses Fraunces, body text DM Sans; both fonts are bundled (offline) and their OFL licences are registered in the licences page. Recurring identity pieces: the three-ripple mark (`WaveMark`), animated bars on the playing song (`WaveBars`) and the wave-shaped seek bar (`WaveTrackShape`).

## Testing

- Unit tests for pure logic and data classes, with `sqflite_common_ffi` for an in-memory database and `package:http/testing.dart` `MockClient` for LRCLIB.
- Widget tests render real screens with fakes (`test/helpers/fakes.dart`): a fake player engine that applies the real `PlaybackQueue` rules, a fake library, permission gateway, lyrics repository and an in-memory collections repository.
