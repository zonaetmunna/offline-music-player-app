import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

@immutable
class LrclibRecord {
  const new({this.syncedLyrics, this.plainLyrics, this.instrumental = false});

  factory fromJson(Map<String, Object?> json) => LrclibRecord(
    syncedLyrics: json['syncedLyrics'] as String?,
    plainLyrics: json['plainLyrics'] as String?,
    instrumental: json['instrumental'] as bool? ?? false,
  );

  final String? syncedLyrics;
  final String? plainLyrics;
  final bool instrumental;
}

class LrclibException implements Exception {
  const new(this.message);
  final String message;

  @override
  String toString() => 'LrclibException: $message';
}

/// Minimal client for the public LRCLIB API (https://lrclib.net). No key is
/// needed. Only the song's title, artist, album and length are sent.
class LrclibClient {
  new({
    required http.Client httpClient,
    required this._userAgent,
    Uri? baseUri,
    this.timeout = const Duration(seconds: 12),
  }) : _http = httpClient,
       _base = baseUri ?? Uri.parse('https://lrclib.net');

  final http.Client _http;
  final String _userAgent;
  final Uri _base;
  final Duration timeout;

  /// Exact-match lookup. Returns null when LRCLIB has no record.
  Future<LrclibRecord?> get({
    required String trackName,
    required String artistName,
    required Duration duration,
    String? albumName,
  }) async {
    final uri = _base.replace(
      path: '/api/get',
      queryParameters: {
        'track_name': trackName,
        'artist_name': artistName,
        if (albumName != null && albumName.isNotEmpty) 'album_name': albumName,
        'duration': '${duration.inSeconds}',
      },
    );
    final http.Response response;
    try {
      response = await _http
          .get(uri, headers: {'User-Agent': _userAgent})
          .timeout(timeout);
    } on Exception catch (e) {
      throw LrclibException('Network error: $e');
    }
    if (response.statusCode == 404) return null;
    if (response.statusCode != 200) {
      throw LrclibException('Unexpected status ${response.statusCode}');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, Object?>) {
      throw const LrclibException('Malformed response');
    }
    return LrclibRecord.fromJson(decoded);
  }
}
