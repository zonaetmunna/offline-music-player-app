import 'package:flutter_test/flutter_test.dart';
import 'package:ondule/features/library/domain/library_snapshot.dart';

import '../../helpers/fixtures.dart';

void main() {
  final library = LibrarySnapshot(sampleSongs);

  test('groups albums with counts and total length', () {
    expect(library.albums.map((a) => a.title), [
      'Low Tide Sessions',
      'Rue des Songes',
      'Salt & Static',
    ]);
    final lowTide = library.albums.first;
    expect(lowTide.songCount, 2);
    expect(lowTide.artist, 'The Tidewater Band');
    expect(lowTide.totalDuration, const Duration(seconds: 247 + 312));
  });

  test('groups artists sorted without leading article', () {
    expect(library.artists.map((a) => a.name), [
      'Élodie Marchand',
      'Mara Quill',
      'The Tidewater Band',
    ]);
    expect(library.artists[1].songCount, 2);
    expect(library.artists[1].albumCount, 1);
  });

  test('album songs follow track numbers', () {
    expect(library.songsForAlbum(2).map((s) => s.title), [
      'Glasshouse',
      'Paper Lanterns',
    ]);
  });

  test('resolve keeps order and skips missing ids', () {
    expect(library.resolve([5, 42, 1]).map((s) => s.id), [5, 1]);
  });

  test('albums with many artists read as various artists', () {
    final mixed = LibrarySnapshot([
      song(1, artist: 'A', albumId: 7),
      song(2, artist: 'B', albumId: 7),
      song(3, artist: 'C', albumId: 7),
    ]);
    expect(mixed.albums.single.artist, 'Various artists');
  });
}
