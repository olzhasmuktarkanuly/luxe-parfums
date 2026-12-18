import 'dart:math';
import '../models/app_user.dart';
import 'secure_storage_service.dart';

/// Понятная ошибка входа/регистрации для показа пользователю.
class AuthFailure implements Exception {
  final String message;

  const AuthFailure(this.message);

  @override
  String toString() => message;
}

/// Вход и регистрация без сервера: аккаунты хранятся на устройстве
/// в зашифрованном хранилище. Демо-аккаунт работает всегда.
class AuthService {
  final SecureStorageService _secure;

  const AuthService(this._secure);

  static const String demoEmail = 'student@narxoz.kz';
  static const String demoPassword = '123456';

  Future<AppUser> signIn(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || password.isEmpty) {
      throw const AuthFailure('Введите email и пароль');
    }
    if (cleanEmail == demoEmail && password == demoPassword) {
      return AppUser(
        email: cleanEmail,
        displayName: AppUser.nameFromEmail(cleanEmail),
      );
    }

    final accounts = await _secure.readAccounts();
    final account = accounts[cleanEmail];
    if (account is Map && account['password'] == password) {
      return AppUser(
        email: cleanEmail,
        displayName: (account['name'] ?? AppUser.nameFromEmail(cleanEmail))
            .toString(),
      );
    }
    throw const AuthFailure('Неверный email или пароль');
  }

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (password.length < 6) {
      throw const AuthFailure('Пароль слишком простой (минимум 6 символов)');
    }
    final accounts = await _secure.readAccounts();
    if (cleanEmail == demoEmail || accounts.containsKey(cleanEmail)) {
      throw const AuthFailure('Этот email уже зарегистрирован');
    }
    // Новый Map (не мутируем старый) + сохраняем в KeyStore/Keychain.
    await _secure.saveAccounts({
      ...accounts,
      cleanEmail: {'name': name.trim(), 'password': password},
    });
    return AppUser(email: cleanEmail, displayName: name.trim());
  }

  /// Имя по email (для восстановления сессии после перезапуска).
  Future<AppUser> userFor(String email) async {
    final accounts = await _secure.readAccounts();
    final account = accounts[email];
    final name = account is Map ? account['name']?.toString() : null;
    return AppUser(
      email: email,
      displayName: (name == null || name.isEmpty)
          ? AppUser.nameFromEmail(email)
          : name,
    );
  }

  /// Случайный токен сессии (как JWT у настоящего сервера).
  String createToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
