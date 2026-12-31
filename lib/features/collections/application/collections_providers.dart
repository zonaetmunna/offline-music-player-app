import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ondule/features/collections/domain/collections_repository.dart';
import 'package:ondule/features/collections/domain/playlist.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/domain/song.dart';

final collectionsRepositoryProvider = Provider<CollectionsRepository>(
  (ref) => throw UnimplementedError('collectionsRepositoryProvider not bound'),
);

final playlistsProvider =
    AsyncNotifierProvider<PlaylistsController, List<Playlist>>(
      PlaylistsController.new,
    );

class PlaylistsController extends AsyncNotifier<List<Playlist>> {
  CollectionsRepository get _repo => ref.read(collectionsRepositoryProvider);

  @override
  Future<List<Playlist>> build() =>
      ref.watch(collectionsRepositoryProvider).playlists();

  Future<int> create(String name, {List<int> songIds = const []}) async {
    final id = await _repo.createPlaylist(name);
    if (songIds.isNotEmpty) await _repo.addSongs(id, songIds);
    await _reload();
    return id;
  }

  Future<void> rename(int id, String name) async {
    await _repo.renamePlaylist(id, name);
    await _reload();
  }

  Future<void> delete(int id) async {
    await _repo.deletePlaylist(id);
    await _reload();
  }

  /// Returns how many songs were new to the playlist.
  Future<int> addSongs(int id, List<int> songIds) async {
    final added = await _repo.addSongs(id, songIds);
    ref.invalidate(playlistSongsProvider(id));
    await _reload();
    return added;
  }

  Future<void> _reload() async {
    state = AsyncData(await _repo.playlists());
  }
}

/// A song at a stored position. Positions can skip numbers when a song was
/// deleted from the phone, so edits use [position], not the list index.
@immutable
class PlaylistEntry {
  const new(this.position, this.song);
  final int position;
  final Song song;
}

final AsyncNotifierProviderFamily<
  PlaylistSongsController,
  List<PlaylistEntry>,
  int
>
playlistSongsProvider = AsyncNotifierProvider.autoDispose
    .family<PlaylistSongsController, List<PlaylistEntry>, int>(
      PlaylistSongsController.new,
    );

class PlaylistSongsController extends AsyncNotifier<List<PlaylistEntry>> {
  new(this.playlistId);

  final int playlistId;

  CollectionsRepository get _repo => ref.read(collectionsRepositoryProvider);

  @override
  Future<List<PlaylistEntry>> build() async {
    final library = await ref.watch(libraryControllerProvider.future);
    final ids = await ref
        .watch(collectionsRepositoryProvider)
        .playlistSongIds(playlistId);
    return [
      for (final (position, id) in ids.indexed)
        if (library.byId[id] case final song?) PlaylistEntry(position, song),
    ];
  }

  Future<void> move(int from, int to) async {
    final entries = [...?state.value];
    if (from == to || from >= entries.length || to >= entries.length) return;
    final dbFrom = entries[from].position;
    final dbTo = entries[to].position;
    final moved = entries.removeAt(from);
    entries.insert(to, moved);
    state = AsyncData(entries);
    await _repo.moveSong(playlistId, dbFrom, dbTo);
    ref.invalidateSelf();
  }

  Future<void> removeAt(int index) async {
    final entries = [...?state.value];
    if (index >= entries.length) return;
    final removed = entries.removeAt(index);
    state = AsyncData(entries);
    await _repo.removeSongAt(playlistId, removed.position);
    ref
      ..invalidate(playlistsProvider)
      ..invalidateSelf();
  }
}

final favoritesProvider = AsyncNotifierProvider<FavoritesController, List<int>>(
  FavoritesController.new,
);

class FavoritesController extends AsyncNotifier<List<int>> {
  @override
  Future<List<int>> build() =>
      ref.watch(collectionsRepositoryProvider).favoriteIds();

  Future<void> toggle(int songId) async {
    final current = state.value ?? const <int>[];
    final makeFavorite = !current.contains(songId);
    state = AsyncData(
      makeFavorite
          ? [songId, ...current]
          : current.where((id) => id != songId).toList(),
    );
    await ref
        .read(collectionsRepositoryProvider)
        .setFavorite(songId, favorite: makeFavorite);
  }
}

final ProviderFamily<bool, int> isFavoriteProvider = Provider.family<bool, int>(
  (ref, songId) =>
      ref.watch(favoritesProvider.select((v) => v.value?.contains(songId))) ??
      false,
);

final favoriteSongsProvider = Provider<AsyncValue<List<Song>>>((ref) {
  final library = ref.watch(libraryControllerProvider);
  final favorites = ref.watch(favoritesProvider);
  return switch ((library, favorites)) {
    (AsyncData(value: final lib), AsyncData(value: final ids)) => AsyncData(
      lib.resolve(ids),
    ),
    (AsyncError(:final error, :final stackTrace), _) ||
    (
      _,
      AsyncError(:final error, :final stackTrace),
    ) => AsyncError(error, stackTrace),
    _ => const AsyncLoading(),
  };
});
