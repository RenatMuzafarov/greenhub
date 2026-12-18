import 'package:material_ui/material_ui.dart';

/// Журнал успішних операцій (найновіша — зверху).
class HistoryList extends StatelessWidget {
  const HistoryList({required this.items, super.key});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          'Історія операцій порожня',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) => ListTile(
        dense: true,
        leading: const Icon(Icons.history),
        title: Text(items[index]),
      ),
    );
  }
}
