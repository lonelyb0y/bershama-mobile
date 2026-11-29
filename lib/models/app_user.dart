import 'role.dart';

/// Demo user (no backend; no real auth). Figma demo accounts.
class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.role,
    this.workplace = '',
    this.id = '',
  });

  final String name;
  final String email;
  final Role role;
  final String workplace;
  final String id;
}
