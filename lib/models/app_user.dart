/// Пользователь приложения.
class AppUser {
  final String email;
  final String displayName;

  const AppUser({required this.email, required this.displayName});

  /// Имя из почты, если пользователь его не указал: student@narxoz.kz -> Student
  static String nameFromEmail(String email) {
    final name = email.split('@').first;
    if (name.isEmpty) return 'User';
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }
}
