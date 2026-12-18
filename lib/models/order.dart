import 'package:equatable/equatable.dart';

/// Оформленный заказ. Хранится в истории заказов на диске (JSON).
class Order extends Equatable {
  final String id;
  final DateTime createdAt;
  final List<String> titles;
  final double subtotal;
  final double discount;
  final double cashbackUsed;
  final double total;
  final double cashbackEarned;
  final String? promoCode;
  final String tierTitle;

  const Order({
    required this.id,
    required this.createdAt,
    required this.titles,
    required this.subtotal,
    required this.discount,
    required this.cashbackUsed,
    required this.total,
    required this.cashbackEarned,
    required this.tierTitle,
    this.promoCode,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: (json['id'] ?? '').toString(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime(2000),
      titles: (json['titles'] as List<dynamic>? ?? const [])
          .map((t) => t.toString())
          .toList(),
      // as num -> toDouble: число может прийти как 100 (int) или 100.5 (double)
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      cashbackUsed: (json['cashbackUsed'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      cashbackEarned: (json['cashbackEarned'] as num?)?.toDouble() ?? 0.0,
      promoCode: json['promoCode'] as String?,
      tierTitle: json['tierTitle'] as String? ?? 'Bronze',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'titles': titles,
        'subtotal': subtotal,
        'discount': discount,
        'cashbackUsed': cashbackUsed,
        'total': total,
        'cashbackEarned': cashbackEarned,
        'promoCode': promoCode,
        'tierTitle': tierTitle,
      };

  int get itemCount => titles.length;

  @override
  List<Object?> get props => [id, createdAt, titles, total];
}
