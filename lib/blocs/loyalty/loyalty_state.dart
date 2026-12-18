import 'package:equatable/equatable.dart';
import '../../models/loyalty_tier.dart';
import '../../models/order.dart';
import '../../models/promo_code.dart';

/// Неизменяемое состояние программы лояльности.
class LoyaltyState extends Equatable {
  final double totalSpent;
  final double cashbackBalance;
  final List<Order> orders;
  final PromoCode? activePromo;
  final Set<String> usedPromoCodes;

  const LoyaltyState({
    this.totalSpent = 0,
    this.cashbackBalance = 0,
    this.orders = const [],
    this.activePromo,
    this.usedPromoCodes = const <String>{},
  });

  /// Промокоды, которые ещё можно применить (для быстрых кнопок в корзине).
  List<String> get availablePromoCodes => PromoCode.catalog
      .map((p) => p.code)
      .where((c) => !usedPromoCodes.contains(c))
      .toList();

  LoyaltyTier get tier => LoyaltyTier.fromSpent(totalSpent);

  /// Сколько осталось потратить до следующего уровня (0 — уровень максимальный).
  double get remainingToNext {
    final next = tier.next;
    if (next == null) return 0;
    return (next.minSpent - totalSpent).clamp(0, double.infinity).toDouble();
  }

  /// Прогресс до следующего уровня от 0.0 до 1.0 (для LinearProgressIndicator).
  double get progressToNext {
    final next = tier.next;
    if (next == null) return 1;
    final range = next.minSpent - tier.minSpent;
    return ((totalSpent - tier.minSpent) / range).clamp(0.0, 1.0).toDouble();
  }

  LoyaltyState copyWith({
    double? totalSpent,
    double? cashbackBalance,
    List<Order>? orders,
    PromoCode? activePromo,
    bool clearPromo = false,
    Set<String>? usedPromoCodes,
  }) {
    return LoyaltyState(
      totalSpent: totalSpent ?? this.totalSpent,
      cashbackBalance: cashbackBalance ?? this.cashbackBalance,
      orders: orders ?? this.orders,
      activePromo: clearPromo ? null : (activePromo ?? this.activePromo),
      usedPromoCodes: usedPromoCodes ?? this.usedPromoCodes,
    );
  }

  factory LoyaltyState.fromJson(Map<String, dynamic> json) {
    return LoyaltyState(
      totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0.0,
      cashbackBalance: (json['cashbackBalance'] as num?)?.toDouble() ?? 0.0,
      orders: (json['orders'] as List<dynamic>? ?? const [])
          .map((o) => Order.fromJson(o as Map<String, dynamic>))
          .toList(),
      usedPromoCodes: (json['usedPromoCodes'] as List<dynamic>? ?? const [])
          .map((c) => c.toString())
          .toSet(),
    );
  }

  /// Активный промокод на диск не пишем: он действует только до оформления.
  Map<String, dynamic> toJson() => {
        'totalSpent': totalSpent,
        'cashbackBalance': cashbackBalance,
        'orders': orders.map((o) => o.toJson()).toList(),
        'usedPromoCodes': usedPromoCodes.toList(),
      };

  @override
  List<Object?> get props =>
      [totalSpent, cashbackBalance, orders, activePromo, usedPromoCodes];
}
