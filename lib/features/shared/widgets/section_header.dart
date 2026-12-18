import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Заголовок секції з необов'язковим підписом праворуч.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.trailing,
    this.trailingWidget,
    super.key,
  });

  final String title;
  final String? trailing;
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.l, bottom: AppSpacing.s),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          ?trailingWidget,
          if (trailing != null) Text(trailing!, style: theme.bodyMedium),
        ],
      ),
    );
  }
}
