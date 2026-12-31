import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';
import 'package:ondule/features/lyrics/presentation/lyrics_view.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  final track = sampleSongs.first;

  Finder selectedLine(String text) => find.byWidgetPredicate(
    (w) =>
        w is Semantics &&
        w.properties.label == text &&
        (w.properties.selected ?? false),
  );

  testWidgets('highlights the line for the current position', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    deps.lyrics.local = const SyncedLyrics([
      LyricLine(Duration(seconds: 1), 'Lights along the harbour'),
      LyricLine(Duration(seconds: 6), 'Ships that never sail'),
      LyricLine(Duration(seconds: 12), 'Waiting for the morning'),
    ], origin: LyricsOrigin.sidecarFile);
    await tester.pumpApp(Scaffold(body: LyricsView(song: track)), deps);

    deps.engine.emitPosition(const Duration(seconds: 7));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(selectedLine('Ships that never sail'), findsOneWidget);
    expect(selectedLine('Lights along the harbour'), findsNothing);
    expect(find.text(LyricsOrigin.sidecarFile.label), findsOneWidget);
  });

  testWidgets('tapping a line seeks to it', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    deps.lyrics.local = const SyncedLyrics([
      LyricLine(Duration(seconds: 1), 'First'),
      LyricLine(Duration(seconds: 9), 'Second'),
    ]);
    await tester.pumpApp(Scaffold(body: LyricsView(song: track)), deps);

    await tester.tap(find.text('Second'));
    await tester.pump();
    expect(deps.engine.calls, contains('seek:9000'));
  });

  testWidgets('shows plain lyrics', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    deps.lyrics.local = const PlainLyrics('Just the words\nno timing');
    await tester.pumpApp(Scaffold(body: LyricsView(song: track)), deps);
    expect(find.text('Just the words\nno timing'), findsOneWidget);
  });

  testWidgets('offers an online lookup, then shows the result', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    deps.lyrics.online = const PlainLyrics('Found online');
    await tester.pumpApp(Scaffold(body: LyricsView(song: track)), deps);

    expect(find.text('No lyrics on this phone'), findsOneWidget);
    await tester.tap(find.text('Find lyrics online'));
    await tester.pump();
    await tester.pump();

    expect(deps.lyrics.onlineCalls, 1);
    expect(find.text('Found online'), findsOneWidget);
  });

  testWidgets('says so when LRCLIB has nothing', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    await tester.pumpApp(Scaffold(body: LyricsView(song: track)), deps);

    await tester.tap(find.text('Find lyrics online'));
    await tester.pump();
    await tester.pump();
    expect(find.text('No lyrics found'), findsOneWidget);
    expect(find.text('Find lyrics online'), findsNothing);
  });

  testWidgets('shows a retry when the lookup fails', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    deps.lyrics.onlineError = Exception('offline');
    await tester.pumpApp(Scaffold(body: LyricsView(song: track)), deps);

    await tester.tap(find.text('Find lyrics online'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Couldn’t reach LRCLIB'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
