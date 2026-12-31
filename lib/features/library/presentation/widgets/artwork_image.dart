import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/app/theme/palette.dart';
import 'package:ondule/core/widgets/wave_mark.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/domain/library_repository.dart';
import 'package:ondule/features/library/domain/song.dart';

/// Artwork from the device, or a generated tile when a file has none.
class ArtworkImage extends ConsumerWidget {
  const new({
    required this.kind,
    required this.id,
    required this.size,
    this.radius = 12,
    this.circular = false,
    super.key,
  });

  new song(Song song, {required double size, double radius = 12, Key? key})
    : this(
        kind: ArtworkKind.song,
        id: song.id,
        size: size,
        radius: radius,
        key: key,
      );

  final ArtworkKind kind;
  final int? id;
  final double size;
  final double radius;
  final bool circular;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = this.id;
    final bytes = id == null
        ? null
        : ref.watch(artworkProvider((kind: kind, id: id))).value;
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final child = bytes == null
        ? ArtworkPlaceholder(seed: id ?? 0, size: size)
        : Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            cacheWidth: pixels,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) =>
                ArtworkPlaceholder(seed: id ?? 0, size: size),
          );
    return SizedBox.square(
      dimension: size,
      child: circular
          ? ClipOval(child: child)
          : ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: child,
            ),
    );
  }
}

class ArtworkPlaceholder extends StatelessWidget {
  const new({required this.seed, required this.size, super.key});

  final int seed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hue = Palette.tileHues[seed.abs() % Palette.tileHues.length];
    final deep = Color.lerp(hue, Colors.black, 0.45)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [hue, deep],
        ),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: WaveMark(
            size: size * 0.42,
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
      ),
    );
  }
}
