import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Журнал переходів станів усіх кубітів (лише debug-збірка).
///
/// Стани мають власний `toString()` без чутливих даних (пароль прихований).
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    if (kDebugMode) {
      debugPrint('[bloc] ${bloc.runtimeType}: ${change.nextState}');
    }
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    if (kDebugMode) {
      debugPrint('[bloc] ${bloc.runtimeType} ERROR: $error');
    }
    super.onError(bloc, error, stackTrace);
  }
}
