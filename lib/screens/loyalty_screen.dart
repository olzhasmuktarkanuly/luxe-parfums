import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/loyalty/loyalty_cubit.dart';
import '../blocs/loyalty/loyalty_state.dart';
import '../models/loyalty_tier.dart';
import '../models/promo_code.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/loyalty_card.dart';
import '../widgets/order_tile.dart';
import '../utils/money.dart';

/// Экран программы лояльности: карточка, таблица уровней, история заказов.
class LoyaltyScreen extends StatelessWidget {
  const LoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loyalty & Orders')),
      body: BlocBuilder<LoyaltyCubit, LoyaltyState>(
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              LoyaltyCard(state: state),
              const SizedBox(height: 12),
              Text(
                'Всего покупок на ${Money.tenge(state.totalSpent)} · '
                'заказов: ${state.orders.length}',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              const _SectionTitle('Уровни'),
              for (final tier in LoyaltyTier.values)
                _TierRow(tier: tier, isCurrent: tier == state.tier),
              const SizedBox(height: 20),
              const _SectionTitle('Промокоды'),
              for (final promo in PromoCode.catalog)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    state.usedPromoCodes.contains(promo.code)
                        ? Icons.check_circle_rounded
                        : Icons.local_offer_outlined,
                  ),
                  title: Text('${promo.code} · −${promo.percent}%'),
                  subtitle: Text(promo.source),
                  trailing: state.usedPromoCodes.contains(promo.code)
                      ? const Text('использован')
                      : null,
                ),
              const SizedBox(height: 20),
              const _SectionTitle('История заказов'),
              if (state.orders.isEmpty)
                const SizedBox(
                  height: 220,
                  child: EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Заказов пока нет',
                    message: 'Оформите первый заказ в корзине.',
                  ),
                )
              else
                for (final order in state.orders) ...[
                  OrderTile(order: order),
                  const SizedBox(height: 8),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _TierRow extends StatelessWidget {
  final LoyaltyTier tier;
  final bool isCurrent;

  const _TierRow({required this.tier, required this.isCurrent});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent ? tier.color : Colors.transparent,
          width: 2,
        ),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: ListTile(
        leading: Icon(tier.icon, color: tier.color, size: 30),
        title: Text(
          tier.title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          'от ${Money.tenge(tier.minSpent)} · '
          'скидка ${tier.discountPercent}% · кэшбэк ${tier.cashbackPercent}%',
        ),
        trailing: isCurrent
            ? Icon(Icons.check_circle_rounded, color: tier.color)
            : null,
      ),
    );
  }
}
