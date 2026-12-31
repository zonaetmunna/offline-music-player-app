import 'package:material_ui/material_ui.dart';
import 'package:ondule/features/collections/domain/playlist.dart';

/// Asks for a playlist name. Returns the cleaned name, or null if cancelled.
Future<String?> showPlaylistNameDialog(
  BuildContext context, {
  String title = 'New playlist',
  String confirmLabel = 'Create',
  String initial = '',
}) => showDialog<String>(
  context: context,
  builder: (_) => _PlaylistNameDialog(
    title: title,
    confirmLabel: confirmLabel,
    initial: initial,
  ),
);

class _PlaylistNameDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.confirmLabel,
    required this.initial,
  });

  final String title;
  final String confirmLabel;
  final String initial;

  @override
  State<_PlaylistNameDialog> createState() => _PlaylistNameDialogState();
}

class _PlaylistNameDialogState extends State<_PlaylistNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  String? get _clean => cleanPlaylistName(_controller.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _clean;
    if (name != null) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'e.g. Late night drives'),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _clean == null ? null : _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

Future<bool> confirmDelete(BuildContext context, String name) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete playlist?'),
        content: Text('“$name” will be removed. The songs stay on your phone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
    false;
