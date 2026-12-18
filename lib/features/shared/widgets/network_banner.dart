import 'dart:async';

import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/features/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Червона плашка вгорі екрана, поки немає Інтернету.
///
/// Віджет лише слухає потік [INetworkMonitor]; уся логіка перевірки мережі
/// живе в сервісі. Підписка обов'язково скасовується в [State.dispose].
class NetworkBanner extends StatefulWidget {
  const NetworkBanner({required this.monitor, required this.child, super.key});

  final INetworkMonitor monitor;
  final Widget child;

  @override
  State<NetworkBanner> createState() => _NetworkBannerState();
}

class _NetworkBannerState extends State<NetworkBanner> {
  StreamSubscription<bool>? _subscription;
  bool _online = true;

  @override
  void initState() {
    super.initState();
    widget.monitor.isOnline().then(_update);
    _subscription = widget.monitor.onStatusChange.listen(_update);
  }

  void _update(bool online) {
    if (mounted && online != _online) setState(() => _online = online);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          child: _online ? const SizedBox(width: double.infinity) : _bar(),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: !_online,
            child: widget.child,
          ),
        ),
      ],
    );
  }

  Widget _bar() {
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
