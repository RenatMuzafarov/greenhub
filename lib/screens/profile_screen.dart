import 'package:greenhub/app/app_routes.dart';
import 'package:greenhub/data/mock_data.dart';
import 'package:greenhub/theme/app_colors.dart';
import 'package:greenhub/theme/app_spacing.dart';
import 'package:greenhub/widgets/info_row.dart';
import 'package:greenhub/widgets/profile_header.dart';
import 'package:greenhub/widgets/responsive_center.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const user = MockData.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: AppSpacing.formMaxWidth + 160,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ProfileHeader(user: user),
              AppSpacing.gapL,
              Card(
                child: Column(
                  children: [
                    InfoRow(
                      icon: Icons.house_siding,
                      label: 'Теплиця',
                      value: user.greenhouse,
                    ),
                    InfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Місто',
                      value: user.city,
                    ),
                    InfoRow(
                      icon: Icons.event_available,
                      label: 'Користувач з',
                      value: user.memberSince,
                    ),
                  ],
                ),
              ),
              AppSpacing.gapL,
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Редагувати профіль'),
              ),
              AppSpacing.gapM,
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.danger,
                ),
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (_) => false,
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Вийти'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
