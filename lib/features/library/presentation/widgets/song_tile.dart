import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/core/widgets/wave_bars.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/library/presentation/widgets/song_actions_sheet.dart';
import 'package:ondule/features/player/application/player_providers.dart';

class SongTile extends ConsumerWidget {
  const new({
    required this.song,
    required this.onTap,
    this.leadingNumber,
    this.trailing,
    super.key,
  });

  final Song song;
  final VoidCallback onTap;

  /// Shows a track number instead of artwork (album view).
  final int? leadingNumber;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isCurrent = ref.watch(
      currentSongProvider.select((s) => s?.id == song.id),
    );
    final playing =
        isCurrent &&
        ref.watch(playbackProvider.select((s) => s.value?.isPlaying ?? false));

    final Widget leading;
    if (leadingNumber != null) {
      leading = SizedBox(
        width: 32,
        child: Center(
          child: isCurrent
              ? WaveBars(playing: playing)
              : Text(
                  '$leadingNumber',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
        ),
      );
    } else {
      leading = Stack(
        alignment: Alignment.center,
        children: [
          ArtworkImage.song(song, size: 52, radius: 14),
          if (isCurrent)
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Colors.black.withValues(alpha: 0.45),
              ),
              alignment: Alignment.center,
              child: WaveBars(playing: playing, color: Colors.white),
            ),
        ],
      );
    }

    return ListTile(
      onTap: onTap,
      leading: leading,
      selected: isCurrent,
      selectedColor: scheme.primary,
      title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${song.artist} · ${formatDuration(song.duration)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing:
          trailing ??
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            tooltip: 'More for ${song.title}',
            onPressed: () => showSongActions(context, song),
          ),
    );
  }
}
