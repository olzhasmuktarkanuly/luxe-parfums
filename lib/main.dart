import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'blocs/auth/auth_cubit.dart';
import 'blocs/auth/auth_state.dart';
import 'blocs/cart/cart_bloc.dart';
import 'blocs/favorites/favorites_cubit.dart';
import 'blocs/loyalty/loyalty_cubit.dart';
import 'providers/theme_provider.dart';
import 'screens/login_screen.dart';
import 'screens/root_screen.dart';
import 'services/auth_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Нужно, чтобы до runApp() можно было работать с плагинами (диск, KeyStore).
  WidgetsFlutterBinding.ensureInitialized();

  // 1) Сохранённые данные читаем ДО runApp(): тема, корзина, избранное,
  //    лояльность. Поэтому тёмная тема видна сразу, без мигания светлой.
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);

  // 2) Восстанавливаем сессию из Keychain/KeyStore, чтобы сразу открыть нужный экран.
  const secureStorage = SecureStorageService();
  final authCubit = AuthCubit(
    auth: const AuthService(secureStorage),
    secureStorage: secureStorage,
  );
  await authCubit.restoreSession();

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider(create: (_) => ThemeProvider(storage)),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<CartBloc>(create: (_) => CartBloc(storage)),
          BlocProvider<FavoritesCubit>(create: (_) => FavoritesCubit(storage)),
          BlocProvider<LoyaltyCubit>(create: (_) => LoyaltyCubit(storage)),
        ],
        child: LuxeParfumsApp(
          startScreen: authCubit.state is AuthSuccess
              ? const RootScreen()
              : const LoginScreen(),
        ),
      ),
    ),
  );
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class LuxeParfumsApp extends StatelessWidget {
  final Widget startScreen;

  const LuxeParfumsApp({super.key, required this.startScreen});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Luxe Parfums',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      scrollBehavior: AppScrollBehavior(),
      home: startScreen,
    );
  }
}
