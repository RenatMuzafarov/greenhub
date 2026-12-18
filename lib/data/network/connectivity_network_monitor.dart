import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:greenhub/domain/services/network_monitor.dart';

/// Монітор мережі на базі `connectivity_plus` + перевірка DNS.
///
/// `connectivity_plus` знає лише тип інтерфейсу (Wi-Fi, мобільна мережа),
/// але Wi-Fi без Інтернету теж трапляється. Тому після кожної зміни
/// додатково перевіряємо, чи резолвиться реальний хост.
class ConnectivityNetworkMonitor implements INetworkMonitor {
  ConnectivityNetworkMonitor({
    Connectivity? connectivity,
    this.probeHost = 'broker.hivemq.com',
  }) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final String probeHost;

  @override
  Future<bool> isOnline() async {
    final types = await _connectivity.checkConnectivity();
    return _hasInterface(types) && await _canResolve();
  }

  @override
  Stream<bool> get onStatusChange => _connectivity.onConnectivityChanged
      .asyncMap((types) async => _hasInterface(types) && await _canResolve())
      .distinct();

  static bool _hasInterface(List<ConnectivityResult> types) =>
      types.any((t) => t != ConnectivityResult.none);

  Future<bool> _canResolve() async {
    try {
      final result = await InternetAddress.lookup(probeHost)
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    }
  }
}
