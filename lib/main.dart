import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ondule/app/app.dart';
import 'package:ondule/app/bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final overrides = await bootstrap();
  runApp(
    ProviderScope(
      overrides: overrides,
      // Failures are shown to the user with a retry button instead.
      retry: (_, _) => null,
      child: const OnduleApp(),
    ),
  );
}
