import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/features/library/application/library_view_providers.dart';

class LibrarySearchField extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LibrarySearchField> createState() => _LibrarySearchFieldState();
}

class _LibrarySearchFieldState extends ConsumerState<LibrarySearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: ref.read(searchQueryProvider),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = ref.watch(searchQueryProvider).isNotEmpty;
    return TextField(
      controller: _controller,
      onChanged: ref.read(searchQueryProvider.notifier).search,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search songs, albums, artists',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: hasText
            ? IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  _controller.clear();
                  ref.read(searchQueryProvider.notifier).clear();
                },
              )
            : null,
      ),
    );
  }
}
