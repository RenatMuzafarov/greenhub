import 'package:equatable/equatable.dart';
import 'package:greenhub/domain/models/user.dart';
import 'package:greenhub/features/shared/notice.dart';

enum SessionStatus { unknown, authenticated, unauthenticated }

/// Незмінний стан сесії: хто увійшов (або ніхто).
class SessionState extends Equatable {
  const SessionState.unknown()
    : status = SessionStatus.unknown,
      user = null,
      notice = null;

  const SessionState.authenticated(User this.user, {this.notice})
    : status = SessionStatus.authenticated;

  const SessionState.unauthenticated({this.notice})
    : status = SessionStatus.unauthenticated,
      user = null;

  final SessionStatus status;
  final User? user;
  final Notice? notice;

  bool get isAuthenticated => status == SessionStatus.authenticated;

  @override
  String toString() =>
      'SessionState(${status.name}, user: ${user?.email}, '
      'notice: ${notice?.message})';

  @override
  List<Object?> get props => [status, user, notice];
}
