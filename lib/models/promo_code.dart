/// Промокоды магазина Luxe Parfums.
/// Каждый код можно использовать один раз (список использованных — в LoyaltyState).
class PromoCode {
  final String code;
  final int percent;
  final String source;

  const PromoCode({
    required this.code,
    required this.percent,
    required this.source,
  });

  static const List<PromoCode> catalog = [
    PromoCode(code: 'NARXOZ10', percent: 10, source: 'Студенческая скидка'),
    PromoCode(code: 'WELCOME5', percent: 5, source: 'Первый заказ'),
    PromoCode(code: 'LUXE15', percent: 15, source: 'Зимняя распродажа'),
  ];

  /// Ищет код без учёта регистра и пробелов. null — такого кода нет.
  static PromoCode? find(String raw) {
    final normalized = raw.trim().toUpperCase();
    for (final promo in catalog) {
      if (promo.code == normalized) return promo;
    }
    return null;
  }
}
