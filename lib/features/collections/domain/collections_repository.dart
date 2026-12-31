import 'package:ondule/features/collections/domain/playlist.dart';

/// Playlists and favourites. Songs are referenced by MediaStore id.
abstract interface class CollectionsRepository {
  Future<List<Playlist>> playlists();
  Future<List<int>> playlistSongIds(int playlistId);
  Future<int> createPlaylist(String name);
  Future<void> renamePlaylist(int playlistId, String name);
  Future<void> deletePlaylist(int playlistId);

  /// Appends songs, skipping ones already in the playlist.
  Future<int> addSongs(int playlistId, List<int> songIds);
  Future<void> removeSongAt(int playlistId, int position);

  /// Moves the song at [from] so it ends up at [to].
  Future<void> moveSong(int playlistId, int from, int to);

  /// Favourite song ids, most recently added first.
  Future<List<int>> favoriteIds();
  Future<void> setFavorite(int songId, {required bool favorite});
}
