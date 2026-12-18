import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../models/product.dart';
import '../services/product_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/explore_product_tile.dart';
import 'product_detail_screen.dart';

const bool kExploreOfflineCache = true;

enum _LoadState { loading, success, error }

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ProductApiService _service = ProductApiService();
  late final StorageService _storage;
  bool _offline = false;

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _query = '';

  _LoadState _state = _LoadState.loading;
  List<Product> _products = [];
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _storage = context.read<StorageService>();
    _loadProducts();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() => _query = value.trim().toLowerCase());
    });
  }

  List<Product> get _visibleProducts {
    if (_query.isEmpty) return _products;
    return _products
        .where((p) =>
            p.title.toLowerCase().contains(_query) ||
            p.category.toLowerCase().contains(_query))
        .toList();
  }

  Future<void> _loadProducts() async {
    setState(() => _state = _LoadState.loading);
    try {
      final items = await _service.fetchProducts();
      if (!mounted) return;
      _storage.saveProducts(StorageService.keyExploreCache, items);
      setState(() {
        _products = items;
        _offline = false;
        _state = _LoadState.success;
      });
    } on ApiException catch (e) {
      // Ошибка сети -> всегда показываем экран ошибки с кнопкой «Повторить».
      // Если есть сохранённый каталог, на этом экране будет и кнопка «Открыть офлайн».
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _state = _LoadState.error;
      });
    }
  }

  /// Показать каталог из кеша (последний успешный ответ API, сохранён через jsonEncode).
  void _openCached() {
    final cached = _storage.loadProducts(StorageService.keyExploreCache);
    if (cached == null || cached.isEmpty) return;
    setState(() {
      _products = cached;
      _offline = true;
      _state = _LoadState.success;
    });
  }

  Future<void> _onRefresh() async {
    try {
      final items = await _service.fetchProducts();
      if (!mounted) return;
      _storage.saveProducts(StorageService.keyExploreCache, items);
      setState(() {
        _products = items;
        _offline = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  List<String> _galleryFor(Product product) {
    bool usable(Product p) => p.id != product.id && p.imageUrl.isNotEmpty;

    final sameCategory = _products
        .where((p) => usable(p) && p.category == product.category)
        .map((p) => p.imageUrl);
    final others = _products
        .where((p) => usable(p) && p.category != product.category)
        .map((p) => p.imageUrl);

    final gallery = <String>[product.imageUrl, ...sameCategory.take(2)];
    for (final url in others) {
      if (gallery.length >= 3) break;
      gallery.add(url);
    }
    return gallery;
  }

  void _openDetail(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          product: product,
          images: _galleryFor(product),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary),
    );
  }

  Widget _buildError() {
    final hasCache = kExploreOfflineCache &&
        (_storage.loadProducts(StorageService.keyExploreCache)?.isNotEmpty ??
            false);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 64, color: AppColors.muted),
            const SizedBox(height: 16),
            const Text(
              'Нет соединения',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(_errorMessage, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            // Retry: просто вызываем загрузку ещё раз (Loading -> Success/Error).
            FilledButton.icon(
              onPressed: _loadProducts,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Повторить'),
            ),
            if (hasCache) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _openCached,
                icon: const Icon(Icons.offline_pin_outlined),
                label: const Text('Открыть сохранённый каталог'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFeed() {
    if (_products.isEmpty) {
      return const EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No products',
        message: 'The server returned an empty list.',
      );
    }
    final visible = _visibleProducts;

    final Widget results = visible.isEmpty
        ? EmptyState(
            icon: Icons.search_off_rounded,
            title: 'No results',
            message: 'Nothing matches "$_query".',
          )
        : RefreshIndicator(
            color: Theme.of(context).colorScheme.primary,
            onRefresh: _onRefresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: visible.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, thickness: 0.6, indent: 106),
              itemBuilder: (context, index) {
                final product = visible[index];
                return ExploreProductTile(
                  product: product,
                  onTap: () => _openDetail(product),
                );
              },
            ),
          );

    return Column(
      children: [
        _buildSearchField(),
        if (_offline) _buildOfflineBanner(),
        Expanded(child: results),
      ],
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search products...',
          prefixIcon: const Icon(Icons.search_rounded),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      color: scheme.primary.withValues(alpha: 0.14),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, size: 18, color: scheme.primary),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Offline mode · showing saved copy',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(onPressed: _loadProducts, child: const Text('Retry')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget body;
    switch (_state) {
      case _LoadState.loading:
        body = _buildLoading();
        break;
      case _LoadState.error:
        body = _buildError();
        break;
      case _LoadState.success:
        body = _buildFeed();
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'LUXE PARFUMS',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 3,
                fontWeight: FontWeight.w700,
                color: AppColors.gold,
              ),
            ),
            Text('Explore'),
          ],
        ),
        actions: [
          // Полная перезагрузка: Loading -> Success / Error (удобно для демо).
          IconButton(
            tooltip: 'Обновить',
            onPressed: _state == _LoadState.loading ? null : _loadProducts,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const CartBadgeButton(),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}
