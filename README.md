# Luxe Parfums — Perfume Store (Android)

Final project for **Mobile Development (RMPFlutter 3301)**, Narxoz University.
A Flutter perfume store with a product catalog, a live REST API catalog, a BLoC shopping cart,
a **loyalty program** (tiers, discounts, cashback, promo codes) and offline persistence.
All prices are in Kazakhstani tenge (₸).

## Screenshots

| Catalog | Product | Cart | Orders & Tier |
|---|---|---|---|
| <img src="docs/screenshots/feed.png" width="200"> | <img src="docs/screenshots/detail.png" width="200"> | <img src="docs/screenshots/cart.png" width="200"> | <img src="docs/screenshots/orders.png" width="200"> |

| Explore (REST) | Error + Retry | Dark Theme | Profile |
|---|---|---|---|
| <img src="docs/screenshots/explore.png" width="200"> | <img src="docs/screenshots/error.png" width="200"> | <img src="docs/screenshots/dark.png" width="200"> | <img src="docs/screenshots/profile.png" width="200"> |

## Special Feature: Loyalty Program

The more a customer spends, the higher their tier and the bigger the benefits.

| Tier | Total spent | Discount | Cashback |
|---|---|---|---|
| Bronze | from 0 ₸ | 0% | 2% |
| Silver | from 150 000 ₸ | 5% | 3% |
| Gold | from 400 000 ₸ | 10% | 5% |
| Platinum | from 800 000 ₸ | 15% | 7% |

- Checkout order: tier discount → promo code → cashback redemption → total and cashback earned.
- After checkout the order is added to the history, and the balance and tier are recalculated.
- One-time promo codes: `NARXOZ10` (−10%), `WELCOME5` (−5%), `LUXE15` (−15%).
- The calculation is a pure function `CheckoutQuote.calculate` (`lib/models/checkout_quote.dart`) covered by unit tests.

## Screens

| Screen | What it does |
|---|---|
| Login / Sign up | Validated forms; accounts and session token stored in encrypted storage |
| Feed | List ↔ grid toggle, Pull-to-Refresh, Hero animation |
| Explore (REST) | `fakestoreapi.com`: Loading → Success → Error with **Retry**, debounced search, offline cache |
| Product | Hero animation, `PageView` photo carousel, add to favorites / cart |
| Cart | `CartBloc`, promo code, cashback, checkout |
| Favorites | `FavoritesCubit`, live badge on the tab |
| Orders | Loyalty tier, promo codes, order history |
| Profile | Tier card, dark mode, notes, log out |

## Architecture

```
lib/
├── main.dart        # loads disk data and session BEFORE runApp, MultiProvider + MultiBlocProvider
├── models/          # Product, Order, LoyaltyTier, PromoCode, CheckoutQuote, AppUser, NoteItem
├── providers/       # ThemeProvider (ChangeNotifier)
├── blocs/           # auth/, cart/, favorites/, loyalty/ (BLoC and Cubit)
├── services/        # HTTP API, SharedPreferences, secure storage, auth, deep links
├── screens/         # app screens
├── widgets/         # reusable widgets
├── theme/           # light and dark themes
└── utils/           # Money — tenge price formatting
```

## Where to Find Things in the Code

| Requirement | File |
|---|---|
| `emit` with a new list | `blocs/cart/cart_bloc.dart`, `blocs/loyalty/loyalty_cubit.dart` |
| `notifyListeners()` | `providers/theme_provider.dart` |
| `watch` in build / `read` in callbacks | `screens/root_screen.dart` (badge), `widgets/add_to_cart_button.dart` |
| `(json['price'] as num).toDouble()` | `models/product.dart` → `Product.fromJson` |
| `try/catch`, `SocketException`, Retry | `services/product_api_service.dart`, `screens/explore_screen.dart` |
| Theme and data loaded before `runApp()` | `main.dart` |
| Disk cache via `jsonEncode` | `services/storage_service.dart` |
| Token in Keychain / KeyStore | `services/secure_storage_service.dart` |

## Dependencies

| Package | Purpose |
|---|---|
| provider | ThemeProvider, dependency injection |
| flutter_bloc, equatable | BLoC/Cubit and state comparison |
| http | REST API requests |
| shared_preferences | theme, cart, favorites, orders (JSON) |
| flutter_secure_storage | encrypted session token and accounts |
| app_links | deep links `narxoz://store/...` |
| flutter_native_splash, flutter_launcher_icons, flutter_lints (dev) | splash screen, app icon, linter |

## Bonus Features

- `flutter_secure_storage`: token and accounts in Keychain / KeyStore
- Deep links: `narxoz://store/product/{id}`, `narxoz://store/promo/{code}`
- Real-time search with 400 ms debounce (Explore)
- Custom app icon and splash screen

Test a deep link on Android:

```bash
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/1"
```

## Getting Started

```bash
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
flutter run
flutter test
flutter build apk --release   # APK: build/app/outputs/flutter-apk/app-release.apk
```

Demo account: `student@narxoz.kz` / `123456` (or sign up with your own).

## Demo (3 minutes)

1. Log in → Feed: switch list ↔ grid, Pull-to-Refresh.
2. Product (Hero + carousel) → Add to cart → the cart badge updates instantly.
3. Explore: products load; turn on airplane mode → tap ⟳ → error screen; turn it off → Retry → products.
4. Cart: apply `NARXOZ10`, use cashback → checkout → the order appears in Orders, tier progress grows.
5. Profile → dark mode.
6. Fully close the app and reopen it: login, theme, cart, favorites and orders are restored.
