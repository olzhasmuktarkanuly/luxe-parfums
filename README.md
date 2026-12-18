# Luxe Parfums — магазин парфюмерии (Android)

Финальный проект по дисциплине **Mobile Development (RMPFlutter 3301)**, Университет Нархоз.
Магазин духов на Flutter: каталог, внешний каталог по REST API, корзина на BLoC,
**программа лояльности** (уровни, скидки, кэшбэк, промокоды) и офлайн-хранение. Все цены в тенге (₸).

## Скриншоты

| Каталог | Товар | Корзина | Заказы и уровень |
|---|---|---|---|
| ![](docs/screenshots/feed.png) | ![](docs/screenshots/detail.png) | ![](docs/screenshots/cart.png) | ![](docs/screenshots/orders.png) |

| Explore (REST) | Ошибка + Retry | Тёмная тема | Профиль |
|---|---|---|---|
| ![](docs/screenshots/explore.png) | ![](docs/screenshots/error.png) | ![](docs/screenshots/dark.png) | ![](docs/screenshots/profile.png) |

## Особенность: программа лояльности

Чем больше покупатель тратит, тем выше уровень и тем больше выгода.

| Уровень | Покупок на сумму | Скидка | Кэшбэк |
|---|---|---|---|
| Bronze | от 0 ₸ | 0% | 2% |
| Silver | от 150 000 ₸ | 5% | 3% |
| Gold | от 400 000 ₸ | 10% | 5% |
| Platinum | от 800 000 ₸ | 15% | 7% |

- В корзине считается: скидка уровня → промокод → списание кэшбэка → итог и будущий кэшбэк.
- После оформления заказ попадает в историю, баланс и уровень пересчитываются.
- Промокоды (одноразовые): `NARXOZ10` (−10%), `WELCOME5` (−5%), `LUXE15` (−15%).
- Расчёт — чистая функция `CheckoutQuote.calculate` (`lib/models/checkout_quote.dart`), покрыта тестами.

## Экраны

| Экран | Что делает |
|---|---|
| Вход / регистрация | Форма с валидацией, аккаунты и токен в зашифрованном хранилище |
| Feed | Список ↔ сетка, Pull-to-Refresh, Hero-анимация фото |
| Explore (REST) | `fakestoreapi.com`: загрузка → лента → ошибка с **Повторить**, поиск с debounce, офлайн-кеш |
| Товар | Hero, карусель фото `PageView`, в избранное, в корзину |
| Корзина | `CartBloc`, промокод, кэшбэк, оформление заказа |
| Избранное | `FavoritesCubit`, бейдж на вкладке |
| Orders | Уровень, промокоды, история заказов |
| Профиль | Карточка уровня, тёмная тема, заметки, выход |

## Архитектура

```
lib/
├── main.dart        # чтение диска и сессии ДО runApp, MultiProvider + MultiBlocProvider
├── models/          # Product, Order, LoyaltyTier, PromoCode, CheckoutQuote, AppUser, NoteItem
├── providers/       # ThemeProvider (ChangeNotifier)
├── blocs/           # auth/, cart/, favorites/, loyalty/ (BLoC и Cubit)
├── services/        # HTTP API, SharedPreferences, secure storage, авторизация, deep links
├── screens/         # экраны
├── widgets/         # переиспользуемые виджеты
├── theme/           # светлая и тёмная тема
└── utils/           # Money — формат цен в тенге
```

## Где что в коде (для защиты)

| Требование | Файл |
|---|---|
| `emit` с новым списком | `blocs/cart/cart_bloc.dart`, `blocs/loyalty/loyalty_cubit.dart` |
| `notifyListeners()` | `providers/theme_provider.dart` |
| `watch` в build / `read` в нажатиях | `screens/root_screen.dart` (бейдж), `widgets/add_to_cart_button.dart` |
| `(json['price'] as num).toDouble()` | `models/product.dart` → `Product.fromJson` |
| `try/catch`, `SocketException`, Retry | `services/product_api_service.dart`, `screens/explore_screen.dart` |
| Тема и данные до `runApp()` | `main.dart` |
| Кеш на диск через `jsonEncode` | `services/storage_service.dart` |
| Токен в Keychain / KeyStore | `services/secure_storage_service.dart` |

## Зависимости

| Пакет | Зачем |
|---|---|
| provider | ThemeProvider, внедрение сервисов |
| flutter_bloc, equatable | BLoC/Cubit и сравнение состояний |
| http | запросы к REST API |
| shared_preferences | тема, корзина, избранное, заказы (JSON) |
| flutter_secure_storage | токен сессии и аккаунты в зашифрованном виде |
| app_links | deep links `narxoz://store/...` |
| flutter_native_splash, flutter_launcher_icons, flutter_lints (dev) | splash, иконка, анализатор |

## Бонусы

- `flutter_secure_storage`: токен и аккаунты в Keychain / KeyStore
- Deep links: `narxoz://store/product/{id}`, `narxoz://store/promo/{code}`
- Поиск с debounce 400 мс (Explore)
- Своя иконка и splash

Проверка deep link на Android:

```bash
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/1"
```

## Запуск

```bash
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter run
flutter test
flutter build apk --release   # APK: build/app/outputs/flutter-apk/app-release.apk
```

Демо-вход: `student@narxoz.kz` / `123456` (или зарегистрируйте свой аккаунт).

## Демо (3 минуты)

1. Вход → Feed: список ↔ сетка, Pull-to-Refresh.
2. Товар (Hero + карусель) → В корзину → бейдж корзины обновился сразу.
3. Explore: загрузка → лента; включить авиарежим → кнопка ⟳ вверху → экран ошибки; выключить → Повторить → лента.
4. Корзина: промокод `NARXOZ10`, «Списать кэшбэк» → оформить → заказ во вкладке Orders, уровень вырос.
5. Профиль → тёмная тема.
6. Полностью закрыть приложение и открыть снова: вход, тема, корзина, избранное и заказы на месте.
