import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/features/permission/domain/audio_access.dart';
import 'package:ondule/features/permission/presentation/permission_gate.dart';

import '../helpers/pump_app.dart';

void main() {
  const child = Text('LIBRARY');

  testWidgets('shows the app when access is granted', (tester) async {
    await tester.pumpApp(const PermissionGate(child: child), TestDeps());
    expect(find.text('LIBRARY'), findsOneWidget);
  });

  testWidgets('explains and asks when access is not granted yet', (
    tester,
  ) async {
    final deps = TestDeps();
    deps.permission.current = AudioAccess.denied;
    await tester.pumpApp(const PermissionGate(child: child), deps);

    expect(find.text('Your music, right here'), findsOneWidget);
    expect(find.text('LIBRARY'), findsNothing);

    await tester.tap(find.text('Allow access to music'));
    await tester.pump();
    await tester.pump();

    expect(deps.permission.requests, 1);
    expect(find.text('LIBRARY'), findsOneWidget);
  });

  testWidgets('stays on the explainer if the user declines', (tester) async {
    final deps = TestDeps();
    deps.permission
      ..current = AudioAccess.denied
      ..onRequest = AudioAccess.denied;
    await tester.pumpApp(const PermissionGate(child: child), deps);

    await tester.tap(find.text('Allow access to music'));
    await tester.pump();
    expect(find.text('Allow access to music'), findsOneWidget);
  });

  testWidgets('offers system settings when access is blocked', (tester) async {
    final deps = TestDeps();
    deps.permission.current = AudioAccess.blocked;
    await tester.pumpApp(const PermissionGate(child: child), deps);

    expect(find.text('Music access is turned off'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pump();
    expect(deps.permission.settingsOpened, 1);

    deps.permission.current = AudioAccess.granted;
    await tester.tap(find.text('I’ve allowed it'));
    await tester.pump();
    await tester.pump();
    expect(find.text('LIBRARY'), findsOneWidget);
  });
}
