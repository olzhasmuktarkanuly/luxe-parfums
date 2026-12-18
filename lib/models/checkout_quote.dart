import 'loyalty_tier.dart';
import 'promo_code.dart';

/// Расчёт итоговой суммы заказа.
/// Чистая функция без Flutter: одни и те же входные данные
/// всегда дают один и тот же результат, поэтому её легко покрыть тестами.
class CheckoutQuote {
  final double subtotal;
  final double tierDiscount;
  final double promoDiscount;
  final double cashbackUsed;
  final double total;
  final double cashbackEarned;

  const CheckoutQuote({
    required this.subtotal,
    required this.tierDiscount,
    required this.promoDiscount,
    required this.cashbackUsed,
    required this.total,
    required this.cashbackEarned,
  });

  /// Порядок расчёта:
  /// 1) скидка уровня от суммы товаров;
  /// 2) промокод от суммы после скидки уровня;
  /// 3) списание кэшбэка (не больше, чем осталось оплатить);
  /// 4) новый кэшбэк начисляется от реально оплаченной суммы.
  factory CheckoutQuote.calculate({
    required double subtotal,
    required LoyaltyTier tier,
    PromoCode? promo,
    double cashbackBalance = 0,
    bool useCashback = false,
  }) {
    final tierDiscount = _round(subtotal * tier.discountPercent / 100);
    final afterTier = subtotal - tierDiscount;
    final promoDiscount =
        promo == null ? 0.0 : _round(afterTier * promo.percent / 100);
    final afterPromo = afterTier - promoDiscount;
    final cashbackUsed = useCashback
        ? _round(cashbackBalance < afterPromo ? cashbackBalance : afterPromo)
        : 0.0;
    final total = _round(afterPromo - cashbackUsed);
    final cashbackEarned = _round(total * tier.cashbackPercent / 100);

    return CheckoutQuote(
      subtotal: _round(subtotal),
      tierDiscount: tierDiscount,
      promoDiscount: promoDiscount,
      cashbackUsed: cashbackUsed,
      total: total,
      cashbackEarned: cashbackEarned,
    );
  }

  double get totalSaved => tierDiscount + promoDiscount + cashbackUsed;

  /// Округление до целого тенге, чтобы не копились ошибки double (0.1 + 0.2).
  static double _round(double value) => value.roundToDouble();
}
