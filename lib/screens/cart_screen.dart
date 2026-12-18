import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../blocs/cart/cart_state.dart';
import '../blocs/loyalty/loyalty_cubit.dart';
import '../models/loyalty_tier.dart';
import '../models/order.dart';
import '../theme/app_theme.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/checkout_summary.dart';
import '../widgets/empty_state.dart';
import '../widgets/promo_code_field.dart';
import 'loyalty_screen.dart';
import '../utils/money.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  /// Локальное состояние экрана: списывать ли кэшбэк в этом заказе.
  bool _useCashback = false;

  void _checkout(CartState cart) {
    final loyalty = context.read<LoyaltyCubit>();
    final tierBefore = loyalty.state.tier;

    final order = loyalty.checkout(cart.items, useCashback: _useCashback);
    context.read<CartBloc>().add(const ClearCartEvent());
    setState(() => _useCashback = false);

    final tierAfter = loyalty.state.tier;
    _showOrderDialog(order, tierAfter != tierBefore ? tierAfter : null);
  }

  void _showOrderDialog(Order order, LoyaltyTier? newTier) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          newTier?.icon ?? Icons.check_circle_rounded,
          color: newTier?.color ?? Colors.green,
          size: 48,
        ),
        title: Text(newTier == null
            ? 'Заказ оформлен'
            : 'Новый уровень: ${newTier.title}!'),
        content: Text(
          'Оплачено ${Money.tenge(order.total)}.\n'
          'Начислено кэшбэка: ${Money.tenge(order.cashbackEarned)}.'
          '${newTier == null ? '' : '\nТеперь ваша скидка −${newTier.discountPercent}%, '
              'кэшбэк ${newTier.cashbackPercent}%.'}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoyaltyScreen()),
              );
            },
            child: const Text('Мои заказы'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartBloc>().state;
    // watch на LoyaltyCubit: при вводе промокода расчёт пересчитается сам.
    final loyalty = context.watch<LoyaltyCubit>();
    final loyaltyState = loyalty.state;
    final quote = loyalty.quoteFor(cart.items, useCashback: _useCashback);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        actions: [
          if (cart.items.isNotEmpty)
            IconButton(
              tooltip: 'Clear all',
              icon: const Icon(Icons.delete_sweep_rounded),
              color: AppColors.danger,
              onPressed: () =>
                  context.read<CartBloc>().add(const ClearCartEvent()),
            ),
        ],
      ),
      body: cart.items.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Add some fragrances from the catalog.',
              buttonLabel: 'Back to Catalog',
              buttonIcon: Icons.arrow_back_rounded,
              onPressed: () => Navigator.pop(context),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                for (final product in cart.items) ...[
                  CartItemTile(product: product),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(loyaltyState.tier.icon,
                                color: loyaltyState.tier.color),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Уровень ${loyaltyState.tier.title}',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const PromoCodeField(),
                        CheckoutSummary(
                          quote: quote,
                          tier: loyaltyState.tier,
                          cashbackBalance: loyaltyState.cashbackBalance,
                          useCashback: _useCashback,
                          onUseCashbackChanged: (value) =>
                              setState(() => _useCashback = value),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: cart.items.isEmpty
          ? null
          : _CheckoutBar(
              itemCount: cart.count,
              total: quote.total,
              saved: quote.totalSaved,
              onCheckout: () => _checkout(cart),
            ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  final int itemCount;
  final double total;
  final double saved;
  final VoidCallback onCheckout;

  const _CheckoutBar({
    required this.itemCount,
    required this.total,
    required this.saved,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total · $itemCount ${itemCount == 1 ? 'item' : 'items'}',
                      style:
                          const TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        Money.tenge(total),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    if (saved > 0)
                      Text(
                        'Экономия ${Money.tenge(saved)}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.green),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: onCheckout,
                icon: const Icon(Icons.lock_rounded, size: 18),
                label: const Text('Checkout'),
                style: FilledButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
