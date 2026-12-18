import 'package:greenhub_backend/src/http_utils.dart';
import 'package:greenhub_backend/src/jwt.dart';
import 'package:greenhub_backend/src/passwords.dart';
import 'package:greenhub_backend/src/store.dart';
import 'package:greenhub_backend/src/validation.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

/// `/auth/register`, `/auth/login`, `/me`.
class AuthRoutes {
  AuthRoutes(this._store, this._jwt);

  final Store _store;
  final Jwt _jwt;

  void mount(Router router) {
    router
      ..post('/auth/register', _register)
      ..post('/auth/login', _login)
      ..get('/me', _me)
      ..patch('/me', _updateMe);
  }

  Future<Response> _register(Request request) async {
    final body = await readJson(request);
    if (body == null) return jsonError(400, 'Очікується JSON');
    final problem = Validation.registration(body);
    if (problem != null) return jsonError(422, problem);
    final email = (body['email'] as String).trim().toLowerCase();
    if (_store.user(email) != null) {
      return jsonError(409, 'Користувач з таким email уже існує');
    }
    final salt = Passwords.newSalt();
    final user = {
      'name': (body['name'] as String).trim(),
      'email': email,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'salt': salt,
      'hash': Passwords.hash(body['password'] as String, salt),
    };
    await _store.putUser(user);
    return jsonOk(_session(user), status: 201);
  }

  Future<Response> _login(Request request) async {
    final body = await readJson(request);
    final email = body?['email'];
    final password = body?['password'];
    final user = email is String ? _store.user(email.trim()) : null;
    if (user == null ||
        password is! String ||
        !Passwords.verify(password, user['salt'], user['hash'])) {
      return jsonError(401, 'Невірний email або пароль');
    }
    return jsonOk(_session(user));
  }

  Response _me(Request request) {
    final user = _store.user(userOf(request));
    if (user == null) return jsonError(404, 'Акаунт не знайдено');
    return jsonOk(_public(user));
  }

  Future<Response> _updateMe(Request request) async {
    final user = _store.user(userOf(request));
    final body = await readJson(request);
    if (user == null) return jsonError(404, 'Акаунт не знайдено');
    final name = body?['name'];
    if (name is! String ||
        name.trim().length < 2 ||
        name.contains(RegExp(r'\d'))) {
      return jsonError(422, "Ім'я: щонайменше 2 літери, без цифр");
    }
    user['name'] = name.trim();
    await _store.putUser(user);
    return jsonOk(_public(user));
  }

  Map<String, dynamic> _session(Map<String, dynamic> user) => {
    'token': _jwt.sign(user['email'] as String),
    'user': _public(user),
  };

  /// Публічні поля — без солі й хешу пароля.
  static Map<String, dynamic> _public(Map<String, dynamic> u) => {
    'name': u['name'],
    'email': u['email'],
    'createdAt': u['createdAt'],
  };
}
