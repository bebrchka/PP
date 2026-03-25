class AppUser {
  final int id;
  final String fullName;
  final String login;
  final String password;
  final String role;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.login,
    required this.password,
    required this.role,
  });

  factory AppUser.fromMap(Map<String, Object?> map) => AppUser(
    id: map['id'] as int,
    fullName: map['full_name'] as String,
    login: map['login'] as String,
    password: map['password'] as String,
    role: map['role'] as String,
  );
}
