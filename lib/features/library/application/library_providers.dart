import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:ondule/features/library/domain/library_repository.dart';
import 'package:ondule/features/library/domain/library_snapshot.dart';

/// Bound in `bootstrap.dart`; tests override it with a fake.
final libraryRepositoryProvider = Provider<LibraryRepository>(
  (ref) => throw UnimplementedError('libraryRepositoryProvider not bound'),
);

final artworkSourceProvider = Provider<ArtworkSource>(
  (ref) => throw UnimplementedError('artworkSourceProvider not bound'),
);

final libraryControllerProvider =
    AsyncNotifierProvider<LibraryController, LibrarySnapshot>(
      LibraryController.new,
    );

class LibraryController extends AsyncNotifier<LibrarySnapshot> {
  @override
  Future<LibrarySnapshot> build() =>
      ref.watch(libraryRepositoryProvider).load();

  Future<void> rescan() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(ref.read(libraryRepositoryProvider).rescan);
  }
}

typedef ArtworkRequest = ({ArtworkKind kind, int id});

final FutureProviderFamily<Uint8List?, ArtworkRequest> artworkProvider =
    FutureProvider.autoDispose.family<Uint8List?, ArtworkRequest>(
      (ref, request) =>
          ref.watch(artworkSourceProvider).load(request.kind, request.id),
    );
