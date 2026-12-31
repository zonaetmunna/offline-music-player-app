import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';
import 'package:ondule/features/lyrics/domain/lyrics_repository.dart';

final lyricsRepositoryProvider = Provider<LyricsRepository>(
  (ref) => throw UnimplementedError('lyricsRepositoryProvider not bound'),
);

@immutable
class LyricsViewData {
  const new(this.lyrics, {this.searchedOnline = false});

  final Lyrics lyrics;

  /// True once LRCLIB was asked, so the view can say "not found" instead of
  /// offering the lookup again.
  final bool searchedOnline;
}

final AsyncNotifierProviderFamily<LyricsController, LyricsViewData, Song>
lyricsProvider = AsyncNotifierProvider.autoDispose
    .family<LyricsController, LyricsViewData, Song>(LyricsController.new);

class LyricsController extends AsyncNotifier<LyricsViewData> {
  new(this.song);

  final Song song;

  @override
  Future<LyricsViewData> build() async =>
      LyricsViewData(await ref.watch(lyricsRepositoryProvider).findLocal(song));

  Future<void> fetchOnline() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final lyrics = await ref.read(lyricsRepositoryProvider).fetchOnline(song);
      return LyricsViewData(lyrics, searchedOnline: true);
    });
  }
}
