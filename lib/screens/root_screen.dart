import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/favorites/favorites_cubit.dart';
import '../blocs/loyalty/loyalty_cubit.dart';
import '../services/deep_link_service.dart';
import '../services/product_api_service.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'feed_screen.dart';
import 'loyalty_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _currentIndex = 0;

  final DeepLinkService _deepLinks = DeepLinkService();
  final ProductApiService _api = ProductApiService();
  StreamSubscription<Uri>? _linkSubscription;
  String? _lastHandledLink;

  static const List<Widget> _screens = [
    FeedScreen(),
    ExploreScreen(),
    FavoritesScreen(),
    LoyaltyScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initDeepLinks() async {
    final initial = await _deepLinks.getInitialLink();
    if (initial != null) _handleLink(initial);

    try {
      _linkSubscription = _deepLinks.linkStream.listen(
        _handleLink,
        onError: (_) {},
      );
    } catch (_) {
      // На некоторых платформах (например, web) поток ссылок недоступен.
    }
  }

  Future<void> _handleLink(Uri uri) async {
    final link = uri.toString();
    if (link == _lastHandledLink) return;
    _lastHandledLink = link;

    final promo = DeepLinkService.promoCodeFromUri(uri);
    if (promo != null) {
      _applyPromoFromLink(promo);
      return;
    }

    final id = DeepLinkService.productIdFromUri(uri);
    if (id == null) return;

    try {
      final product = await _api.fetchProductById(id);
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(
            product: product,
            images: [product.imageUrl],
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  /// Промокод пришёл по ссылке narxoz://store/promo/CODE.
  void _applyPromoFromLink(String code) {
    final result = context.read<LoyaltyCubit>().applyPromo(code);
    final message = switch (result) {
      PromoResult.applied => 'Промокод ${code.toUpperCase()} применён в корзине',
      PromoResult.alreadyUsed => 'Промокод ${code.toUpperCase()} уже использован',
      PromoResult.unknown => 'Промокод ${code.toUpperCase()} не найден',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    // watch внутри build: при добавлении в избранное на экране товара
    // бейдж на вкладке Favorites обновится сразу.
    final favoritesCount = context.watch<FavoritesCubit>().state.length;

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Feed',
          ),
          const NavigationDestination(
            icon: Icon(Icons.travel_explore_outlined),
            selectedIcon: Icon(Icons.travel_explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: favoritesCount > 0,
              label: Text('$favoritesCount'),
              child: const Icon(Icons.favorite_border),
            ),
            selectedIcon: Badge(
              isLabelVisible: favoritesCount > 0,
              label: Text('$favoritesCount'),
              child: const Icon(Icons.favorite),
            ),
            label: 'Favorites',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
