import 'package:flutter_test/flutter_test.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';
import 'package:ondule/features/player/presentation/now_playing_screen.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  Future<TestDeps> open(WidgetTester tester) async {
    final deps = TestDeps(songs: sampleSongs)..engine.load(sampleSongs);
    await tester.pumpApp(const NowPlayingScreen(), deps);
    return deps;
  }

  testWidgets('shows the current song', (tester) async {
    await open(tester);
    expect(find.text('Harbour Lights'), findsOneWidget);
    expect(find.text('The Tidewater Band'), findsOneWidget);
    expect(find.byTooltip('Previous'), findsOneWidget);
  });

  testWidgets('play button starts playback', (tester) async {
    final deps = await open(tester);
    await tester.tap(find.bySemanticsLabel('Play'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(deps.engine.calls, contains('play'));
    expect(find.bySemanticsLabel('Pause'), findsOneWidget);
  });

  testWidgets('next, shuffle and repeat reach the engine', (tester) async {
    final deps = await open(tester);

    await tester.tap(find.byTooltip('Next'));
    await tester.pump();
    expect(find.text('Paper Lanterns'), findsOneWidget);

    await tester.tap(find.byTooltip('Shuffle off'));
    await tester.pump();
    expect(deps.engine.calls, contains('shuffle:true'));
    expect(find.byTooltip('Shuffle on'), findsOneWidget);

    await tester.tap(find.byTooltip(QueueRepeat.off.label));
    await tester.pump();
    expect(deps.engine.snapshot.queue.repeat, QueueRepeat.all);
  });

  testWidgets('favourite button toggles', (tester) async {
    final deps = await open(tester);
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.pump();
    expect(await deps.collections.favoriteIds(), [1]);
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
  });

  testWidgets('queue sheet lists songs and can jump', (tester) async {
    final deps = await open(tester);
    await tester.tap(find.text('Queue'));
    await tester.pumpAndSettle();

    expect(find.text('5 songs'), findsOneWidget);
    await tester.tap(find.text('Northbound'));
    await tester.pump();
    expect(deps.engine.calls, contains('jump:3'));
  });

  testWidgets('queue sheet removes songs', (tester) async {
    final deps = await open(tester);
    await tester.tap(find.text('Queue'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove Glasshouse from queue'));
    await tester.pump();
    expect(deps.engine.snapshot.queue.length, 4);
  });
}
