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

  User copyWith({String? name}) =>
      User(name: name ?? this.name, email: email, createdAt: createdAt);
}
