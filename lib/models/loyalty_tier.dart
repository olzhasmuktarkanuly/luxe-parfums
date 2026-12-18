import 'package:flutter/material.dart';

/// Уровни программы лояльности (пороги в тенге).
/// Чем больше покупатель потратил за всё время, тем выше уровень,
/// а значит больше постоянная скидка и процент кэшбэка.
enum LoyaltyTier {
  bronze(
    title: 'Bronze',
    minSpent: 0,
    discountPercent: 0,
    cashbackPercent: 2,
    color: Color(0xFFB0793F),
    icon: Icons.workspace_premium_outlined,
  ),
  silver(
    title: 'Silver',
    minSpent: 150000,
    discountPercent: 5,
    cashbackPercent: 3,
    color: Color(0xFF8E9AA6),
    icon: Icons.workspace_premium,
  ),
  gold(
    title: 'Gold',
    minSpent: 400000,
    discountPercent: 10,
    cashbackPercent: 5,
    color: Color(0xFFC9A24D),
    icon: Icons.military_tech_rounded,
  ),
  platinum(
    title: 'Platinum',
    minSpent: 800000,
    discountPercent: 15,
    cashbackPercent: 7,
    color: Color(0xFF5B5F97),
    icon: Icons.diamond_rounded,
  );

  const LoyaltyTier({
    required this.title,
    required this.minSpent,
    required this.discountPercent,
    required this.cashbackPercent,
    required this.color,
    required this.icon,
  });

  final String title;
  final double minSpent;
  final int discountPercent;
  final int cashbackPercent;
  final Color color;
  final IconData icon;

  /// Уровень по сумме всех покупок.
  /// Идём с самого высокого уровня вниз и берём первый подходящий.
  static LoyaltyTier fromSpent(double totalSpent) {
    for (final tier in LoyaltyTier.values.reversed) {
      if (totalSpent >= tier.minSpent) return tier;
    }
    return LoyaltyTier.bronze;
  }

  /// Следующий уровень или null, если уже максимальный.
  LoyaltyTier? get next =>
      index + 1 < LoyaltyTier.values.length ? LoyaltyTier.values[index + 1] : null;
}
