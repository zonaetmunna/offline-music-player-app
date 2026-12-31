import 'dart:typed_data';

import 'package:ondule/features/library/domain/library_snapshot.dart';

abstract interface class LibraryRepository {
  /// Reads every music file the system knows about.
  Future<LibrarySnapshot> load();

  /// Asks the system to re-index storage, then reloads.
  Future<LibrarySnapshot> rescan();
}

enum ArtworkKind { song, album }

/// Loads embedded or album artwork as encoded image bytes.
abstract interface class ArtworkSource {
  Future<Uint8List?> load(ArtworkKind kind, int id, {int size = 400});
}
