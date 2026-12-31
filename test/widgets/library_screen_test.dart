import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/features/library/presentation/library_screen.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  testWidgets('lists songs alphabetically with a count', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    await tester.pumpApp(const LibraryScreen(), deps);

    expect(find.text('Ondule'), findsOneWidget);
    expect(find.text('5 songs'), findsOneWidget);
    final first = tester.getTopLeft(find.text('Café de Nuit')).dy;
    final second = tester.getTopLeft(find.text('Glasshouse')).dy;
    expect(first, lessThan(second));
  });

  testWidgets('tapping a song plays the visible list from there', (
    tester,
  ) async {
    final deps = TestDeps(songs: sampleSongs);
    await tester.pumpApp(const LibraryScreen(), deps);

    await tester.tap(find.text('Glasshouse'));
    await tester.pump();

    expect(deps.engine.calls, contains('playQueue:1'));
    expect(deps.engine.snapshot.current!.title, 'Glasshouse');
  });

  testWidgets('search filters and shows a no-match message', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    await tester.pumpApp(const LibraryScreen(), deps);

    await tester.enterText(find.byType(TextField), 'tidewater');
    await tester.pump();
    expect(find.text('Harbour Lights'), findsOneWidget);
    expect(find.text('Glasshouse'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('Nothing matches'), findsOneWidget);
  });

  testWidgets('albums tab shows album cards', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    await tester.pumpApp(const LibraryScreen(), deps);

    await tester.tap(find.text('Albums'));
    await tester.pumpAndSettle();
    expect(find.text('Low Tide Sessions'), findsOneWidget);
    expect(find.text('Rue des Songes'), findsOneWidget);
  });

  testWidgets('empty library explains what to do and can rescan', (
    tester,
  ) async {
    final deps = TestDeps();
    await tester.pumpApp(const LibraryScreen(), deps);

    expect(find.text('No songs yet'), findsOneWidget);
    expect(deps.library.loads, 1);
    await tester.tap(find.text('Rescan library'));
    await tester.pump();
    await tester.pump();
    expect(deps.library.loads, 2);
  });
}
