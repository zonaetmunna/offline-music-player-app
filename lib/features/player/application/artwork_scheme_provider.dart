import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/domain/library_repository.dart';

typedef SchemeRequest = ({int songId, Brightness brightness});

/// A colour scheme taken from the song's artwork, or null when the song has
/// none (the app palette is used then).
final FutureProviderFamily<ColorScheme?, SchemeRequest> artworkSchemeProvider =
    FutureProvider.autoDispose.family<ColorScheme?, SchemeRequest>((
      ref,
      request,
    ) async {
      final bytes = await ref.watch(
        artworkProvider((kind: ArtworkKind.song, id: request.songId)).future,
      );
      if (bytes == null) return null;
      try {
        return await ColorScheme.fromImageProvider(
          provider: MemoryImage(bytes),
          brightness: request.brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        );
      } on Exception {
        return null;
      }
    });
