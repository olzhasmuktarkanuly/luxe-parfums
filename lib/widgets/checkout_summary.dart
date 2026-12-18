import 'package:flutter/material.dart';
import '../models/checkout_quote.dart';
import '../models/loyalty_tier.dart';
import '../theme/app_theme.dart';
import '../utils/money.dart';

/// Блок с расчётом заказа: товары, скидки, кэшбэк, итог.
class CheckoutSummary extends StatelessWidget {
  final CheckoutQuote quote;
  final LoyaltyTier tier;
  final double cashbackBalance;
  final bool useCashback;
  final ValueChanged<bool> onUseCashbackChanged;

  const CheckoutSummary({
    super.key,
    required this.quote,
    required this.tier,
    required this.cashbackBalance,
    required this.useCashback,
    required this.onUseCashbackChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: useCashback,
          onChanged: cashbackBalance > 0 ? onUseCashbackChanged : null,
          title: const Text('Списать кэшбэк'),
          subtitle: Text('Доступно ${Money.tenge(cashbackBalance)}'),
          secondary: const Icon(Icons.savings_outlined),
        ),
        const Divider(),
        _line('Товары', quote.subtotal),
        if (quote.tierDiscount > 0)
          _line('Скидка ${tier.title} −${tier.discountPercent}%',
              -quote.tierDiscount,
              color: Colors.green),
        if (quote.promoDiscount > 0)
          _line('Промокод', -quote.promoDiscount, color: Colors.green),
        if (quote.cashbackUsed > 0)
          _line('Оплачено кэшбэком', -quote.cashbackUsed, color: Colors.green),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.card_giftcard_rounded,
                size: 18, color: AppColors.gold),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Вы получите ${Money.tenge(quote.cashbackEarned)} кэшбэка '
                '(${tier.cashbackPercent}%)',
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _line(String label, double value, {Color? color}) {
    final sign = value < 0 ? '−' : '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 14.5, color: color)),
          ),
          Text(
            '$sign${Money.tenge(value.abs())}',
            style: TextStyle(
                fontSize: 14.5, fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
