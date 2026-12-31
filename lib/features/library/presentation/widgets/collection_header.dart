import 'package:material_ui/material_ui.dart';

/// Header for album, artist, playlist and favourites screens: artwork,
/// title, a details line and the Play / Shuffle pair.
class CollectionHeader extends StatelessWidget {
  const new({
    required this.artwork,
    required this.title,
    required this.details,
    required this.onPlay,
    required this.onShuffle,
    this.eyebrow,
    super.key,
  });

  final Widget artwork;
  final String? eyebrow;
  final String title;
  final String details;
  final VoidCallback? onPlay;
  final VoidCallback? onShuffle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: artwork),
          const SizedBox(height: 24),
          if (eyebrow != null)
            Text(
              eyebrow!.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                letterSpacing: 1.6,
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 4),
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.headlineMedium),
          ),
          const SizedBox(height: 6),
          Text(
            details,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onPlay,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Play'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShuffle,
                  icon: const Icon(Icons.shuffle_rounded),
                  label: const Text('Shuffle'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
