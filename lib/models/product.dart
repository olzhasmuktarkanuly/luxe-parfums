import 'package:equatable/equatable.dart';
import '../utils/money.dart';

/// Товар. Цена [price] всегда в тенге.
class Product extends Equatable {
  final String id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String imageUrl;
  final double rating;
  final int reviewCount;

  final bool isNew;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.rating,
    this.reviewCount = 0,
    this.isNew = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingRaw = json['rating'];
    final ratingMap =
        ratingRaw is Map<String, dynamic> ? ratingRaw : <String, dynamic>{};

    return Product(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] as String?)?.trim() ?? 'Untitled product',
      // as num: сервер может прислать 110 (int) или 109.95 (double).
      // Без as num строка `json['price'] as double` упала бы на целом числе.
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description:
          json['description'] as String? ?? 'No description available.',
      category: json['category'] as String? ?? 'general',
      imageUrl: json['image'] as String? ?? '',
      rating: (ratingMap['rate'] as num?)?.toDouble() ?? 0.0,
      reviewCount: (ratingMap['count'] as num?)?.toInt() ?? 0,
      isNew: json['isNew'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'description': description,
        'category': category,
        'image': imageUrl,
        'rating': {'rate': rating, 'count': reviewCount},
        'isNew': isNew,
      };

  @override
  List<Object?> get props => [
        id,
        title,
        price,
        description,
        category,
        imageUrl,
        rating,
        reviewCount,
        isNew,
      ];

  String get priceLabel => Money.tenge(price);

  String get ratingLabel => rating.toStringAsFixed(1);

  String get deepLink => 'narxoz://store/product/$id';

  String get categoryLabel {
    if (category != category.toLowerCase()) return category;
    return category
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
