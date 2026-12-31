import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/app/theme/app_theme.dart';
import 'package:ondule/core/storage/key_value_store.dart';
import 'package:ondule/features/collections/application/collections_providers.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/lyrics/application/lyrics_providers.dart';
import 'package:ondule/features/permission/application/audio_access_controller.dart';
import 'package:ondule/features/permission/domain/audio_access.dart';
import 'package:ondule/features/player/application/player_providers.dart';
import 'package:ondule/features/player/data/prefs_playback_memory.dart';
import 'package:ondule/features/settings/application/settings_providers.dart';
import 'package:ondule/features/settings/data/settings_store.dart';

import 'fakes.dart';

/// Everything a screen might need, replaced by fakes. Tests reach into the
/// fields to arrange state and verify calls.
class TestDeps {
  new({List<Song> songs = const []}) : library = FakeLibraryRepository(songs);

  final FakeLibraryRepository library;
  final engine = FakePlayerEngine();
  final permission = FakePermissionGateway(AudioAccess.granted);
  final lyrics = FakeLyricsRepository();
  final collections = MemoryCollectionsRepository();
  final store = MemoryKeyValueStore();

  List<Override> get overrides => [
    libraryRepositoryProvider.overrideWithValue(library),
    artworkSourceProvider.overrideWithValue(FakeArtworkSource()),
    playerEngineProvider.overrideWithValue(engine),
    playbackMemoryProvider.overrideWithValue(PrefsPlaybackMemory(store)),
    audioPermissionGatewayProvider.overrideWithValue(permission),
    lyricsRepositoryProvider.overrideWithValue(lyrics),
    collectionsRepositoryProvider.overrideWithValue(collections),
    settingsStoreProvider.overrideWithValue(SettingsStore(store)),
    appVersionProvider.overrideWith((ref) => '1.0.0 (1)'),
  ];
}

extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget child, TestDeps deps) async {
    await pumpWidget(
      ProviderScope(
        overrides: deps.overrides,
        retry: (_, _) => null,
        child: MaterialApp(theme: AppTheme.light(), home: child),
      ),
    );
    await pump();
    await pump();
  }
}
