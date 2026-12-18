import 'package:flutter/material.dart';
import '../blocs/loyalty/loyalty_state.dart';
import '../utils/money.dart';

/// Карточка лояльности: уровень, кэшбэк и прогресс до следующего уровня.
class LoyaltyCard extends StatelessWidget {
  final LoyaltyState state;
  final VoidCallback? onTap;

  const LoyaltyCard({super.key, required this.state, this.onTap});

  @override
  Widget build(BuildContext context) {
    final tier = state.tier;
    final next = tier.next;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [tier.color, Color.lerp(tier.color, Colors.black, 0.35)!],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(tier.icon, color: Colors.white, size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${tier.title} member',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (onTap != null)
                    const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Chip(text: '−${tier.discountPercent}% на всё'),
                  _Chip(text: '${tier.cashbackPercent}% кэшбэк'),
                  _Chip(
                      text:
                          'Баланс: ${Money.tenge(state.cashbackBalance)}'),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: state.progressToNext,
                  minHeight: 8,
                  color: Colors.white,
                  backgroundColor: Colors.white24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                next == null
                    ? 'Максимальный уровень — спасибо, что вы с нами!'
                    : 'Ещё ${Money.tenge(state.remainingToNext)} до ${next.title}',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;

  const _Chip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}
