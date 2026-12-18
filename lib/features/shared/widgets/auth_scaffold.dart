import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:greenhub/features/shared/theme/app_spacing.dart';
import 'package:greenhub/features/shared/widgets/app_logo.dart';
import 'package:greenhub/features/shared/widgets/responsive_center.dart';
import 'package:material_ui/material_ui.dart';

/// Спільний каркас для екранів входу та реєстрації.
///
/// Логотип, заголовок, форма у картці та «підвал» з посиланням —
/// однакові для обох екранів, тому винесені в один віджет.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.title,
    required this.subtitle,
    required this.children,
    this.footer,
    this.showBack = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final Widget? footer;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: showBack ? AppBar() : null,
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: AppSpacing.formMaxWidth,
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!showBack) const SizedBox(height: AppSpacing.xl),
              const AppLogo(),
              AppSpacing.gapL,
              Text(
                title,
                textAlign: TextAlign.center,
                style: text.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              AppSpacing.gapS,
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: AppColors.textSecondary),
              ),
              AppSpacing.gapL,
              ...children,
              if (footer != null) ...[AppSpacing.gapM, footer!],
            ],
          ),
        ),
      ),
    );
  }
}
