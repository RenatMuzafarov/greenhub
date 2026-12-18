import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/features/auth/cubit/auth_form_state.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:greenhub/features/shared/notice.dart';

const offlineMessage = "Немає з'єднання з Інтернетом. Перевірте мережу";

/// Спільна логіка форм входу та реєстрації.
abstract class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit(
    this.auth,
    INetworkMonitor network,
    SessionCubit session, {
    required bool isRegistration,
  }) : _network = network,
       _session = session,
       super(AuthFormState(isRegistration: isRegistration));

  final IAuthRepository auth;
  final INetworkMonitor _network;
  final SessionCubit _session;

  void nameChanged(String v) => emit(state.copyWith(name: v));
  void emailChanged(String v) => emit(state.copyWith(email: v.trim()));
  void passwordChanged(String v) => emit(state.copyWith(password: v));
  void confirmChanged(String v) => emit(state.copyWith(confirm: v));

  void togglePasswordVisibility() =>
      emit(state.copyWith(passwordVisible: !state.passwordVisible));

  /// Конкретна дія: вхід або реєстрація.
  Future<User> authenticate(AuthFormState form);

  Future<void> submit() async {
    if (state.submitting) return;
    emit(state.copyWith(submitted: true));
    if (!state.isValid) return;
    if (!await _network.isOnline()) {
      emit(state.copyWith(failure: const Notice.error(offlineMessage)));
      return;
    }
    emit(state.copyWith(submitting: true));
    try {
      final user = await authenticate(state);
      if (!isClosed) emit(state.copyWith(submitting: false));
      _session.signedIn(user);
    } on AppException catch (e) {
      if (isClosed) return;
      emit(state.copyWith(submitting: false, failure: Notice.error(e.message)));
    }
  }
}

class LoginCubit extends AuthFormCubit {
  LoginCubit(super.auth, super.network, super.session)
    : super(isRegistration: false);

  @override
  Future<User> authenticate(AuthFormState f) =>
      auth.login(email: f.email, password: f.password);
}

class RegistrationCubit extends AuthFormCubit {
  RegistrationCubit(super.auth, super.network, super.session)
    : super(isRegistration: true);

  @override
  Future<User> authenticate(AuthFormState f) =>
      auth.register(name: f.name, email: f.email, password: f.password);
}
