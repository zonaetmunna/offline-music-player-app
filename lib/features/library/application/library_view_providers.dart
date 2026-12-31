import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/domain/album.dart';
import 'package:ondule/features/library/domain/artist.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/domain/song_sort.dart';

final searchQueryProvider = NotifierProvider<SearchQuery, String>(
  SearchQuery.new,
);

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void search(String query) {
    state = query.trimLeft();
  }

  void clear() => state = '';
}

typedef SortChoice = ({SongSort sort, bool descending});

final songSortProvider = NotifierProvider<SongSortController, SortChoice>(
  SongSortController.new,
);

class SongSortController extends Notifier<SortChoice> {
  @override
  SortChoice build() => (sort: SongSort.title, descending: false);

  /// Picking the active sort again flips its direction.
  void choose(SongSort sort) {
    state = state.sort == sort
        ? (sort: sort, descending: !state.descending)
        : (sort: sort, descending: false);
  }
}

final visibleSongsProvider = Provider<AsyncValue<List<Song>>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final choice = ref.watch(songSortProvider);
  return ref
      .watch(libraryControllerProvider)
      .whenData(
        (library) => sortSongs(
          searchSongs(library.songs, query),
          choice.sort,
          descending: choice.descending,
        ),
      );
});

final visibleAlbumsProvider = Provider<AsyncValue<List<Album>>>((ref) {
  final query = ref.watch(searchQueryProvider);
  return ref
      .watch(libraryControllerProvider)
      .whenData(
        (library) => searchByName(
          library.albums,
          query,
          (album) => '${album.title} ${album.artist}',
        ),
      );
});

final visibleArtistsProvider = Provider<AsyncValue<List<Artist>>>((ref) {
  final query = ref.watch(searchQueryProvider);
  return ref
      .watch(libraryControllerProvider)
      .whenData(
        (library) => searchByName(library.artists, query, (a) => a.name),
      );
});
