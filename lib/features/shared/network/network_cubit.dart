import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/services/network_monitor.dart';

/// Стан мережі: `true` — онлайн. Підписка скасовується в [close].
class NetworkCubit extends Cubit<bool> {
  NetworkCubit(this._monitor) : super(true) {
    _monitor.isOnline().then(_set);
    _subscription = _monitor.onStatusChange.listen(_set);
  }

  final INetworkMonitor _monitor;
  late final StreamSubscription<bool> _subscription;

  Future<bool> check() async {
    final online = await _monitor.isOnline();
    _set(online);
    return online;
  }

  void _set(bool online) {
    if (!isClosed) emit(online);
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
