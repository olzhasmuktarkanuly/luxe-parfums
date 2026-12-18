import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/product_seed.dart';

/// Фото товара.
/// 1) товары каталога (seed_N) — фото из seedPhotos (так фото есть,
///    даже если в кеше на диске лежит старая версия каталога);
/// 2) товары из REST API — их собственная картинка;
/// 3) товары без картинки (добавленные кнопкой «+») — запасное фото.
/// Если фото не загрузилось (нет сети) — показываем нарисованный флакон из assets.
class ProductImage extends StatelessWidget {
  final Product product;
  final String? url;
  final BoxFit fit;
  final double iconSize;

  const ProductImage({
    super.key,
    required this.product,
    this.url,
    this.fit = BoxFit.cover,
    this.iconSize = 44,
  });

  static const List<String> _sparePhotos = [
    'https://images.unsplash.com/photo-1761329842950-f3551938e4da?auto=format&fit=crop&w=600&q=80',
    'https://images.unsplash.com/photo-1622618991746-fe6004db3a47?auto=format&fit=crop&w=600&q=80',
  ];

  static const List<String> _spareAssets = [
    'assets/products/bottle_a.png',
    'assets/products/bottle_b.png',
  ];

  /// Индекс запасной картинки по id — у товара всегда одна и та же.
  static int _spareIndex(Product p) => p.id.hashCode.abs() % _sparePhotos.length;

  /// Адрес фото для товара.
  static String photoUrlFor(Product product, {String? url}) {
    // Явно переданный адрес (страница карусели) важнее фото по умолчанию.
    if (url != null && url.isNotEmpty) return url;
    final seed = seedPhotos[product.id];
    if (seed != null) return seed;
    final source = url ?? product.imageUrl;
    return source.isNotEmpty ? source : _sparePhotos[_spareIndex(product)];
  }

  /// Галерея для карусели PageView: фото товара + ещё 2 фото флаконов.
  static List<String> galleryFor(Product product) {
    final main = photoUrlFor(product);
    final others = seedPhotos.values.where((u) => u != main).toList();
    final start = _spareIndex(product);
    return [
      main,
      others[start % others.length],
      others[(start + 3) % others.length],
    ];
  }

  /// Нарисованный флакон для офлайна.
  static String offlineAssetFor(Product product) =>
      seedPhotos.containsKey(product.id)
          ? 'assets/products/${product.id}.png'
          : _spareAssets[_spareIndex(product)];

  @override
  Widget build(BuildContext context) {
    return Image.network(
      photoUrlFor(product, url: url),
      width: double.infinity,
      height: double.infinity,
      fit: fit,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Container(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
      errorBuilder: (context, error, stackTrace) => Image.asset(
        offlineAssetFor(product),
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }
}
