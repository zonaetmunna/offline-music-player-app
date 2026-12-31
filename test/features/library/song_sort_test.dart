import 'package:flutter_test/flutter_test.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/domain/song_sort.dart';
import 'package:ondule/features/library/domain/text_normalize.dart';

import '../../helpers/fixtures.dart';

void main() {
  List<String> titles(Iterable<Song> songs) => [for (final s in songs) s.title];

  group('sortSongs', () {
    test('by title ignores case, accents and leading articles', () {
      final songs = [
        song(1, title: 'the Zephyr'),
        song(2, title: 'Échoes'),
        song(3, title: 'apple Tree'),
      ];
      expect(titles(sortSongs(songs, SongSort.title)), [
        'apple Tree',
        'Échoes',
        'the Zephyr',
      ]);
    });

    test('by artist falls back to title', () {
      expect(titles(sortSongs(sampleSongs, SongSort.artist)), [
        'Café de Nuit',
        'Glasshouse',
        'Paper Lanterns',
        'Harbour Lights',
        'Northbound',
      ]);
    });

    test('recently added puts newest first and undated last', () {
      final songs = [...sampleSongs, song(9, title: 'No Date')];
      final sorted = titles(sortSongs(songs, SongSort.dateAdded));
      expect(sorted.first, 'Glasshouse');
      expect(sorted.last, 'No Date');
    });

    test('descending reverses the order', () {
      final asc = titles(sortSongs(sampleSongs, SongSort.duration));
      final desc = titles(
        sortSongs(sampleSongs, SongSort.duration, descending: true),
      );
      expect(desc, asc.reversed.toList());
      expect(asc.first, 'Glasshouse');
    });

    test('does not modify the input', () {
      final input = [...sampleSongs];
      sortSongs(input, SongSort.title);
      expect(input, sampleSongs);
    });
  });

  group('searchSongs', () {
    test('matches title, artist or album, ignoring case', () {
      expect(titles(searchSongs(sampleSongs, 'tidewater')), [
        'Harbour Lights',
        'Northbound',
      ]);
      expect(titles(searchSongs(sampleSongs, 'SALT')), [
        'Paper Lanterns',
        'Glasshouse',
      ]);
    });

    test('ignores accents both ways', () {
      expect(titles(searchSongs(sampleSongs, 'cafe')), ['Café de Nuit']);
      expect(titles(searchSongs(sampleSongs, 'elodie')), ['Café de Nuit']);
    });

    test('requires every term to match', () {
      expect(titles(searchSongs(sampleSongs, 'mara glass')), ['Glasshouse']);
      expect(searchSongs(sampleSongs, 'mara harbour'), isEmpty);
    });

    test('blank query returns everything', () {
      expect(searchSongs(sampleSongs, '   ').length, sampleSongs.length);
    });
  });

  test('searchByName filters generic items', () {
    expect(searchByName(['Low Tide', 'Salt'], 'tide', (s) => s), ['Low Tide']);
  });

  test('sortKey strips articles but not whole words', () {
    expect(sortKey('The Band'), 'band');
    expect(sortKey('Theory'), 'theory');
    expect(sortKey('A'), 'a');
  });
}
