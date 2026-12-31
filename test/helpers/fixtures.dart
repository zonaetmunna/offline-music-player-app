import 'package:ondule/features/library/domain/song.dart';

Song song(
  int id, {
  String? title,
  String artist = 'Mara Quill',
  String album = 'Salt & Static',
  int albumId = 10,
  int seconds = 214,
  int? track,
  DateTime? added,
  String? path,
}) => Song(
  id: id,
  title: title ?? 'Song $id',
  artist: artist,
  album: album,
  albumId: albumId,
  uri: 'content://media/external/audio/media/$id',
  path: path,
  duration: Duration(seconds: seconds),
  trackNumber: track,
  dateAdded: added,
);

/// A small, believable library used across tests.
final sampleSongs = <Song>[
  song(
    1,
    title: 'Harbour Lights',
    artist: 'The Tidewater Band',
    album: 'Low Tide Sessions',
    albumId: 1,
    track: 1,
    seconds: 247,
    added: DateTime(2025, 3, 2),
  ),
  song(
    2,
    title: 'Paper Lanterns',
    albumId: 2,
    track: 2,
    seconds: 198,
    added: DateTime(2025, 6, 14),
  ),
  song(
    3,
    title: 'Café de Nuit',
    artist: 'Élodie Marchand',
    album: 'Rue des Songes',
    albumId: 3,
    track: 1,
    seconds: 263,
    added: DateTime(2024, 11, 30),
  ),
  song(
    4,
    title: 'Northbound',
    artist: 'The Tidewater Band',
    album: 'Low Tide Sessions',
    albumId: 1,
    track: 2,
    seconds: 312,
    added: DateTime(2025, 1, 9),
  ),
  song(
    5,
    title: 'Glasshouse',
    albumId: 2,
    track: 1,
    seconds: 176,
    added: DateTime(2025, 8, 21),
  ),
];
