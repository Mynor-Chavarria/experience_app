class AuthUserEntity {
  const AuthUserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final AuthUserRole role;

  bool get isAdmin => role == AuthUserRole.admin;
  bool get isClient => role == AuthUserRole.client;
}

enum AuthUserRole {
  admin('admin', 'Admin'),
  client('client', 'Cliente');

  const AuthUserRole(this.value, this.label);

  final String value;
  final String label;

  static AuthUserRole fromValue(String? value) {
    return switch (value) {
      'admin' => AuthUserRole.admin,
      'client' => AuthUserRole.client,
      _ => AuthUserRole.client,
    };
  }
}
