import 'package:flutter/material.dart';
import '../models/order.dart';
import '../theme/app_theme.dart';
import '../utils/money.dart';

/// Строка в истории заказов.
class OrderTile extends StatelessWidget {
  final Order order;

  const OrderTile({super.key, required this.order});

  String get _date {
    final d = order.createdAt;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}.${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        leading: const Icon(Icons.receipt_long_rounded),
        title: Text(
          '${Money.tenge(order.total)} · ${order.itemCount} шт.',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('$_date · ${order.tierTitle}'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final title in order.titles)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $title'),
            ),
          const SizedBox(height: 6),
          Text(
            'Скидка ${Money.tenge(order.discount)} · '
            'кэшбэком ${Money.tenge(order.cashbackUsed)} · '
            'начислено ${Money.tenge(order.cashbackEarned)}'
            '${order.promoCode == null ? '' : ' · код ${order.promoCode}'}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
