import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/features/shared/network/network_cubit.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Червона плашка вгорі екрана, поки немає Інтернету.
///
/// Стан мережі надає [NetworkCubit]; віджет лише перемальовується.
class NetworkBanner extends StatelessWidget {
  const NetworkBanner({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final online = context.watch<NetworkCubit>().state;
    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          child: online ? const SizedBox(width: double.infinity) : _bar(),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: !online,
            child: child,
          ),
        ),
      ],
    );
  }

  static Widget _bar() {
    return const Material(
      color: AppColors.danger,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.wifi_off, color: Colors.white),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Немає з'єднання з Інтернетом · обмежений режим",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
