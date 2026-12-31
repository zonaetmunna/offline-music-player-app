import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:ondule/core/db/app_database.dart';
import 'package:ondule/core/storage/shared_prefs_store.dart';
import 'package:ondule/features/collections/application/collections_providers.dart';
import 'package:ondule/features/collections/data/sqlite_collections_repository.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/data/media_store_library.dart';
import 'package:ondule/features/lyrics/application/lyrics_providers.dart';
import 'package:ondule/features/lyrics/data/local_lyrics_source.dart';
import 'package:ondule/features/lyrics/data/lrclib_client.dart';
import 'package:ondule/features/lyrics/data/lyrics_cache.dart';
import 'package:ondule/features/lyrics/data/lyrics_repository_impl.dart';
import 'package:ondule/features/permission/application/audio_access_controller.dart';
import 'package:ondule/features/permission/data/device_audio_permission.dart';
import 'package:ondule/features/player/application/player_providers.dart';
import 'package:ondule/features/player/data/notification_artwork.dart';
import 'package:ondule/features/player/data/ondule_audio_handler.dart';
import 'package:ondule/features/player/data/prefs_playback_memory.dart';
import 'package:ondule/features/settings/application/settings_providers.dart';
import 'package:ondule/features/settings/data/settings_store.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Composition root: builds the real implementations once and hands them to
/// Riverpod as overrides. Everything below this file depends on interfaces.
Future<List<Override>> bootstrap() async {
  _registerFontLicenses();

  final store = await SharedPrefsStore.create();
  final database = await AppDatabase.open(
    factory: databaseFactory,
    path: p.join(await getDatabasesPath(), 'ondule.db'),
  );
  final info = await PackageInfo.fromPlatform();

  final artwork = MediaStoreArtwork();
  final library = MediaStoreLibrary(artwork);
  final memory = PrefsPlaybackMemory(store);

  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());

  final handler = await AudioService.init(
    builder: () => OnduleAudioHandler(
      player: AudioPlayer(),
      memory: memory,
      artUri: NotificationArtwork(artwork, getTemporaryDirectory).call,
    ),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.zonaetmunna.ondule.playback',
      androidNotificationChannelName: 'Playback',
      androidNotificationChannelDescription: 'Controls for the song playing',
      androidNotificationIcon: 'drawable/ic_stat_ondule',
    ),
  );
  // Pause when headphones are unplugged.
  session.becomingNoisyEventStream.listen((_) => unawaited(handler.pause()));

  final lyrics = LyricsRepositoryImpl(
    local: const FileLyricsSource(),
    cache: LyricsCache(database),
    lrclib: LrclibClient(
      httpClient: http.Client(),
      userAgent: 'Ondule/${info.version} (offline music player for Android)',
    ),
  );

  return [
    libraryRepositoryProvider.overrideWithValue(library),
    artworkSourceProvider.overrideWithValue(artwork),
    playerEngineProvider.overrideWithValue(handler),
    playbackMemoryProvider.overrideWithValue(memory),
    lyricsRepositoryProvider.overrideWithValue(lyrics),
    collectionsRepositoryProvider.overrideWithValue(
      SqliteCollectionsRepository(database),
    ),
    audioPermissionGatewayProvider.overrideWithValue(DeviceAudioPermission()),
    settingsStoreProvider.overrideWithValue(SettingsStore(store)),
    appVersionProvider.overrideWith(
      (ref) => '${info.version} (${info.buildNumber})',
    ),
  ];
}

void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in [
      ('Fraunces', 'OFL-Fraunces.txt'),
      ('DM Sans', 'OFL-DMSans.txt'),
    ]) {
      final text = await rootBundle.loadString('assets/licenses/$file');
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}
