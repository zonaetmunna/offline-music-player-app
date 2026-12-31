import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/widgets/empty_state.dart';

class NoMatches extends StatelessWidget {
  const new({required this.query, super.key});

  final String query;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.search_off_rounded,
    title: 'Nothing matches',
    message: 'No results for “$query”. Try fewer words or check the spelling.',
  );
}
