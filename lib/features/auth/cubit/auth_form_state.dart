import 'package:equatable/equatable.dart';
import 'package:greenhub/domain/validators.dart';
import 'package:greenhub/features/shared/notice.dart';

/// Незмінний стан форми входу / реєстрації.
///
/// Помилки полів обчислюються з поточних значень; показуються, коли поле
/// вже заповнюється або була спроба відправити форму.
class AuthFormState extends Equatable {
  const AuthFormState({
    required this.isRegistration,
    this.name = '',
    this.email = '',
    this.password = '',
    this.confirm = '',
    this.submitted = false,
    this.passwordVisible = false,
    this.submitting = false,
    this.failure,
  });

  final bool isRegistration;
  final String name;
  final String email;
  final String password;
  final String confirm;
  final bool submitted;
  final bool passwordVisible;
  final bool submitting;
  final Notice? failure;

  String? get nameError =>
      isRegistration ? _shown(name, Validators.name(name)) : null;

  String? get emailError => _shown(email, Validators.email(email));

  String? get passwordError => _shown(
    password,
    isRegistration
        ? Validators.password(password)
        : (password.isEmpty ? 'Введіть пароль' : null),
  );

  String? get confirmError => isRegistration
      ? _shown(confirm, Validators.confirm(() => password)(confirm))
      : null;

  bool get isValid =>
      [
        nameError,
        emailError,
        passwordError,
        confirmError,
      ].every((e) => e == null) &&
      submitted;

  String? _shown(String value, String? error) =>
      submitted || value.isNotEmpty ? error : null;

  AuthFormState copyWith({
    String? name,
    String? email,
    String? password,
    String? confirm,
    bool? submitted,
    bool? passwordVisible,
    bool? submitting,
    Notice? failure,
  }) => AuthFormState(
    isRegistration: isRegistration,
    name: name ?? this.name,
    email: email ?? this.email,
    password: password ?? this.password,
    confirm: confirm ?? this.confirm,
    submitted: submitted ?? this.submitted,
    passwordVisible: passwordVisible ?? this.passwordVisible,
    submitting: submitting ?? this.submitting,
    failure: failure,
  );

  /// Без пароля — стан потрапляє в журнал [AppBlocObserver].
  @override
  String toString() =>
      'AuthFormState(email: $email, password: <${password.length} симв.>, '
      'submitted: $submitted, submitting: $submitting, '
      'failure: ${failure?.message})';

  @override
  List<Object?> get props => [
    name,
    email,
    password,
    confirm,
    submitted,
    passwordVisible,
    submitting,
    failure,
  ];
}
