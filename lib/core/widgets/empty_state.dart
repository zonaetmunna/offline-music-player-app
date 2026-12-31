import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/widgets/wave_mark.dart';

/// Friendly, centred message for empty lists and blocked states.
class EmptyState extends StatelessWidget {
  const new({
    required this.title,
    required this.message,
    this.icon,
    this.action,
    this.secondaryAction,
    super.key,
  });

  final String title;
  final String message;
  final IconData? icon;
  final Widget? action;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary.withValues(alpha: 0.1),
                  ),
                  alignment: Alignment.center,
                  child: icon == null
                      ? WaveMark(size: 52, color: scheme.primary)
                      : Icon(icon, size: 48, color: scheme.primary),
                ),
              ),
              const SizedBox(height: 28),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              if (action != null) ...[const SizedBox(height: 28), action!],
              if (secondaryAction != null) ...[
                const SizedBox(height: 8),
                secondaryAction!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
