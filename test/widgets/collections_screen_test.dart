import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/features/collections/presentation/collections_screen.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  testWidgets('shows favourites and an empty playlist hint', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    await deps.collections.setFavorite(2, favorite: true);
    await tester.pumpApp(const CollectionsScreen(), deps);

    expect(find.text('Favourites'), findsOneWidget);
    expect(find.text('1 song'), findsOneWidget);
    expect(find.textContaining('No playlists yet'), findsOneWidget);
  });

  testWidgets('creates a playlist from the dialog', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    await tester.pumpApp(const CollectionsScreen(), deps);

    await tester.tap(find.text('New playlist'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sunday morning');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Sunday morning'), findsOneWidget);
    expect(find.text('0 songs'), findsOneWidget);
  });

  testWidgets('create button stays disabled for a blank name', (tester) async {
    final deps = TestDeps(songs: sampleSongs);
    await tester.pumpApp(const CollectionsScreen(), deps);

    await tester.tap(find.text('New playlist'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Create'),
    );
    expect(button.onPressed, isNull);
  });
}
