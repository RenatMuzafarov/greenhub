/// Користувач застосунку (доменна модель, без залежностей від Flutter).
class User {
  const User({
    required this.name,
    required this.email,
    required this.createdAt,
  });

  final String name;
  final String email;
  final DateTime createdAt;

  String get firstName => name.split(' ').first;

  String get initials => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  /// Розбір відповіді API (`/me`, `/auth/login`).
  factory User.fromJson(Map<String, dynamic> json) => User(
    name: json['name'] as String,
    email: json['email'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  User copyWith({String? name}) =>
      User(name: name ?? this.name, email: email, createdAt: createdAt);
}
