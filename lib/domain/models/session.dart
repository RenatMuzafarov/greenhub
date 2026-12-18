/// Сесія авторизованого користувача.
///
/// Токен — випадковий рядок, що підтверджує вхід; після [expiresAt] сесія
/// вважається недійсною і користувач має увійти знову.
class Session {
  const Session({
    required this.email,
    required this.token,
    required this.expiresAt,
  });

  final String email;
  final String token;
  final DateTime expiresAt;

  bool isExpired([DateTime? now]) => (now ?? DateTime.now()).isAfter(expiresAt);

  Map<String, Object?> toJson() => {
    'email': email,
    'token': token,
    'expiresAt': expiresAt.toIso8601String(),
  };

  factory Session.fromJson(Map<String, Object?> json) => Session(
    email: json['email']! as String,
    token: json['token']! as String,
    expiresAt: DateTime.parse(json['expiresAt']! as String),
  );
}
