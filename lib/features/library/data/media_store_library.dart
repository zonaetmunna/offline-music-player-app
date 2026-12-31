import 'package:flutter/services.dart';
import 'package:ondule/features/library/data/media_store_row.dart';
import 'package:ondule/features/library/domain/library_repository.dart';
import 'package:ondule/features/library/domain/library_snapshot.dart';

/// Talks to `MediaStoreChannel.kt`, which queries Android's MediaStore.
///
/// A small native channel is used instead of a plugin so the app only needs
/// the audio permission (the common plugins also demand photo or write
/// access before they answer).
const mediaStoreChannel = MethodChannel('com.zonaetmunna.ondule/media_store');

class MediaStoreLibrary implements LibraryRepository {
  new(this._artwork, {this._channel = mediaStoreChannel});

  final MediaStoreArtwork _artwork;
  final MethodChannel _channel;

  @override
  Future<LibrarySnapshot> load() async {
    final rows = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'songs',
    );
    return LibrarySnapshot(
      (rows ?? const []).map(songFromRow).nonNulls.toList(),
    );
  }

  /// MediaStore indexes new files on its own; a rescan re-reads it and
  /// forgets cached artwork in case files changed.
  @override
  Future<LibrarySnapshot> rescan() {
    _artwork.clear();
    return load();
  }
}

/// Artwork via MediaStore thumbnails, with a small LRU cache so scrolling
/// back up does not decode the same images again.
class MediaStoreArtwork implements ArtworkSource {
  new({this._channel = mediaStoreChannel, this.cacheSize = 160});

  final MethodChannel _channel;
  final int cacheSize;
  // Map literals keep insertion order, which makes this a simple LRU.
  final _cache = <String, Uint8List?>{};

  void clear() => _cache.clear();

  @override
  Future<Uint8List?> load(ArtworkKind kind, int id, {int size = 400}) async {
    final key = '${kind.name}:$id:$size';
    if (_cache.containsKey(key)) {
      final hit = _cache.remove(key);
      return _cache[key] = hit;
    }
    Uint8List? bytes;
    try {
      bytes = await _channel.invokeMethod<Uint8List>('artwork', {
        'kind': kind.name,
        'id': id,
        'size': size,
      });
    } on PlatformException {
      bytes = null;
    }
    final value = (bytes == null || bytes.isEmpty) ? null : bytes;
    _cache[key] = value;
    if (_cache.length > cacheSize) _cache.remove(_cache.keys.first);
    return value;
  }
}
