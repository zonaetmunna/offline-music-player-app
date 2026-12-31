import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ondule/features/lyrics/data/lrclib_client.dart';

void main() {
  LrclibClient client(MockClientHandler handler) =>
      LrclibClient(httpClient: MockClient(handler), userAgent: 'Ondule/test');

  test('sends an exact-match query with metadata and user agent', () async {
    late http.Request seen;
    final result =
        await client((request) async {
          seen = request;
          return http.Response(
            jsonEncode({
              'syncedLyrics': '[00:01.00]Hi',
              'plainLyrics': 'Hi',
              'instrumental': false,
            }),
            200,
          );
        }).get(
          trackName: 'Harbour Lights',
          artistName: 'The Tidewater Band',
          albumName: 'Low Tide Sessions',
          duration: const Duration(seconds: 247),
        );

    expect(seen.url.host, 'lrclib.net');
    expect(seen.url.path, '/api/get');
    expect(seen.url.queryParameters, {
      'track_name': 'Harbour Lights',
      'artist_name': 'The Tidewater Band',
      'album_name': 'Low Tide Sessions',
      'duration': '247',
    });
    expect(seen.headers['User-Agent'], 'Ondule/test');
    expect(result!.syncedLyrics, '[00:01.00]Hi');
  });

  test('returns null on 404', () async {
    final result = await client(
      (_) async => http.Response('{"message":"not found"}', 404),
    ).get(trackName: 'x', artistName: 'y', duration: Duration.zero);
    expect(result, isNull);
  });

  test('decodes UTF-8 bodies', () async {
    final result = await client(
      (_) async => http.Response.bytes(
        utf8.encode(jsonEncode({'plainLyrics': 'Café de nuit'})),
        200,
      ),
    ).get(trackName: 'x', artistName: 'y', duration: Duration.zero);
    expect(result!.plainLyrics, 'Café de nuit');
  });

  test('throws LrclibException on server errors', () async {
    expect(
      client((_) async => http.Response('oops', 500))
          .get(trackName: 'x', artistName: 'y', duration: Duration.zero),
      throwsA(isA<LrclibException>()),
    );
  });

  test('wraps network failures', () async {
    expect(
      client((_) async => throw http.ClientException('offline'))
          .get(trackName: 'x', artistName: 'y', duration: Duration.zero),
      throwsA(isA<LrclibException>()),
    );
  });
}
