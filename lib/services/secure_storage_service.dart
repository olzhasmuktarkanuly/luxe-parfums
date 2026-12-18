import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Сессия, сохранённая после входа.
class StoredSession {
  final String email;
  final String token;

  const StoredSession({required this.email, required this.token});
}

/// Зашифрованное хранилище (Android KeyStore / iOS Keychain).
/// Здесь лежит всё секретное: токен сессии и аккаунты с паролями.
/// В SharedPreferences (обычный XML-файл) это хранить нельзя.
class SecureStorageService {
  static const String _keyToken = 'auth_token';
  static const String _keyEmail = 'auth_email';
  static const String _keyAccounts = 'accounts';

  final FlutterSecureStorage _storage;

  const SecureStorageService([this._storage = const FlutterSecureStorage()]);

  Future<void> saveSession({
    required String email,
    required String token,
  }) async {
    try {
      await _storage.write(key: _keyToken, value: token);
      await _storage.write(key: _keyEmail, value: email);
    } catch (_) {
      // Хранилище недоступно (редкий случай) — просто не запоминаем вход.
    }
  }

  Future<StoredSession?> readSession() async {
    try {
      final token = await _storage.read(key: _keyToken);
      final email = await _storage.read(key: _keyEmail);
      if (token == null || email == null) return null;
      return StoredSession(email: email, token: token);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    try {
      await _storage.delete(key: _keyToken);
      await _storage.delete(key: _keyEmail);
    } catch (_) {
      // Нечего удалять — не ошибка.
    }
  }

  /// Аккаунты: { email: { name, password } } в виде JSON-строки.
  Future<Map<String, dynamic>> readAccounts() async {
    try {
      final raw = await _storage.read(key: _keyAccounts);
      if (raw == null) return {};
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> saveAccounts(Map<String, dynamic> accounts) async {
    try {
      await _storage.write(key: _keyAccounts, value: jsonEncode(accounts));
    } catch (_) {
      // Не удалось сохранить — аккаунт будет жить до перезапуска.
    }
  }
}
