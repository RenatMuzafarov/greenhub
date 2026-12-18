import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenhub/features/auth/cubit/auth_form_cubit.dart';
import 'package:greenhub/features/auth/cubit/auth_form_state.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:greenhub/features/session/session_state.dart';

import '../fakes/fake_repositories.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeNetworkMonitor network;
  late SessionCubit session;

  setUp(() async {
    auth = FakeAuthRepository();
    network = FakeNetworkMonitor();
    session = SessionCubit(auth);
    await auth.register(
      name: 'Ірина',
      email: 'ira@mail.com',
      password: 'a1b2c3d4',
    );
    await auth.logout();
  });

  LoginCubit build() => LoginCubit(auth, network, session);

  blocTest<LoginCubit, AuthFormState>(
    'порожня форма: лише показ помилок, без запиту',
    build: build,
    act: (c) => c.submit(),
    verify: (c) {
      expect(c.state.emailError, isNotNull);
      expect(c.state.passwordError, 'Введіть пароль');
      expect(session.state.status, SessionStatus.unknown);
    },
  );

  blocTest<LoginCubit, AuthFormState>(
    'без мережі — повідомлення, сесія не змінюється',
    build: build,
    setUp: () => network.online = false,
    act: (c) => c
      ..emailChanged('ira@mail.com')
      ..passwordChanged('a1b2c3d4')
      ..submit(),
    verify: (c) {
      expect(c.state.failure?.message, offlineMessage);
      expect(session.state.isAuthenticated, isFalse);
    },
  );

  blocTest<LoginCubit, AuthFormState>(
    'невірний пароль → failure від репозиторію',
    build: build,
    act: (c) => c
      ..emailChanged('ira@mail.com')
      ..passwordChanged('wrong123')
      ..submit(),
    skip: 3,
    expect: () => [
      isA<AuthFormState>().having((s) => s.submitting, 'submitting', isTrue),
      isA<AuthFormState>()
          .having((s) => s.submitting, 'submitting', isFalse)
          .having(
            (s) => s.failure?.message,
            'failure',
            'Невірний email або пароль',
          ),
    ],
  );

  blocTest<LoginCubit, AuthFormState>(
    'успіх → SessionCubit.authenticated',
    build: build,
    act: (c) => c
      ..emailChanged('ira@mail.com')
      ..passwordChanged('a1b2c3d4')
      ..submit(),
    verify: (_) => expect(session.state.user?.firstName, 'Ірина'),
  );

  blocTest<RegistrationCubit, AuthFormState>(
    'реєстрація: різні паролі не проходять валідацію',
    build: () => RegistrationCubit(auth, network, session),
    act: (c) => c
      ..nameChanged('Олег')
      ..emailChanged('oleg@mail.com')
      ..passwordChanged('a1b2c3d4')
      ..confirmChanged('a1b2c3d5')
      ..submit(),
    verify: (c) {
      expect(c.state.confirmError, isNotNull);
      expect(session.state.isAuthenticated, isFalse);
    },
  );

  test('видимість пароля перемикається у стані', () {
    final c = build()..togglePasswordVisibility();
    expect(c.state.passwordVisible, isTrue);
  });
}
