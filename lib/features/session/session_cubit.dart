import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/domain/repositories/auth_repository.dart';
import 'package:greenhub/features/session/session_state.dart';
import 'package:greenhub/features/shared/notice.dart';

/// Глобальний стан автентифікації (singleton у get_it).
///
/// Навігацію між входом і головним екраном виконує слухач у корені
/// застосунку, тож екрани про маршрути після входу/виходу не знають.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._auth) : super(const SessionState.unknown());

  final IAuthRepository _auth;

  /// Автологін: відновлення збереженої сесії при запуску.
  Future<void> restore() async {
    final user = await _auth.currentUser();
    emit(
      user == null
          ? const SessionState.unauthenticated()
          : SessionState.authenticated(user),
    );
  }

  void signedIn(User user) => emit(SessionState.authenticated(user));

  Future<void> rename(String name) async {
    final user = state.user;
    if (user == null) return;
    try {
      final saved = await _auth.updateProfile(user.copyWith(name: name));
      emit(
        SessionState.authenticated(
          saved,
          notice: const Notice("Ім'я оновлено"),
        ),
      );
    } on AppException catch (e) {
      emit(SessionState.authenticated(user, notice: Notice.error(e.message)));
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    emit(const SessionState.unauthenticated());
  }

  /// Сервер відхилив токен (401) — сесію завершено примусово.
  Future<void> expired() async {
    await _auth.logout();
    emit(
      const SessionState.unauthenticated(
        notice: Notice.error('Сесія закінчилась. Увійдіть знову'),
      ),
    );
  }
}
