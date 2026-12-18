import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../../services/secure_storage_service.dart';
import 'auth_state.dart';

/// Авторизация: AuthInitial -> AuthLoading -> AuthSuccess / AuthError.
class AuthCubit extends Cubit<AuthState> {
  final AuthService _auth;
  final SecureStorageService _secureStorage;

  AuthCubit({
    required AuthService auth,
    required SecureStorageService secureStorage,
  })  : _auth = auth,
        _secureStorage = secureStorage,
        super(const AuthInitial());

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    try {
      final user = await _auth.signIn(email, password);
      await _onSignedIn(user);
    } on AuthFailure catch (e) {
      if (!isClosed) emit(AuthError(e.message));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    try {
      final user =
          await _auth.signUp(name: name, email: email, password: password);
      await _onSignedIn(user);
    } on AuthFailure catch (e) {
      if (!isClosed) emit(AuthError(e.message));
    }
  }

  /// Вызывается в main() до runApp(): если токен есть в Keychain/KeyStore,
  /// сразу открываем главный экран (вход повторно не нужен).
  Future<void> restoreSession() async {
    final session = await _secureStorage.readSession();
    if (session == null) return;
    final user = await _auth.userFor(session.email);
    if (!isClosed) emit(_success(user));
  }

  Future<void> logout() async {
    emit(const AuthInitial());
    await _secureStorage.clearSession();
  }

  Future<void> _onSignedIn(AppUser user) async {
    // Токен храним в зашифрованном хранилище, а не в SharedPreferences.
    await _secureStorage.saveSession(
      email: user.email,
      token: _auth.createToken(),
    );
    if (!isClosed) emit(_success(user));
  }

  AuthSuccess _success(AppUser user) =>
      AuthSuccess(username: user.displayName, email: user.email);
}
