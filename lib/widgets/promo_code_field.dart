import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/loyalty/loyalty_cubit.dart';

/// Поле ввода промокода. Если код уже применён — показывает его с кнопкой «убрать».
class PromoCodeField extends StatefulWidget {
  const PromoCodeField({super.key});

  @override
  State<PromoCodeField> createState() => _PromoCodeFieldState();
}

class _PromoCodeFieldState extends State<PromoCodeField> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final code = _controller.text;
    if (code.trim().isEmpty) return;
    final result = context.read<LoyaltyCubit>().applyPromo(code);
    setState(() {
      _error = switch (result) {
        PromoResult.applied => null,
        PromoResult.unknown => 'Такого промокода нет',
        PromoResult.alreadyUsed => 'Этот промокод уже использован',
      };
    });
    if (result == PromoResult.applied) {
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final promo = context.select((LoyaltyCubit c) => c.state.activePromo);
    final codes =
        context.select((LoyaltyCubit c) => c.state.availablePromoCodes);

    if (promo != null) {
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.local_offer_rounded, color: Colors.green),
        title: Text('${promo.code} · −${promo.percent}%'),
        subtitle: Text(promo.source),
        trailing: IconButton(
          tooltip: 'Убрать промокод',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.read<LoyaltyCubit>().removePromo(),
        ),
      );
    }

    final field = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _apply(),
            decoration: InputDecoration(
              isDense: true,
              labelText: 'Промокод',
              hintText: 'например, NARXOZ10',
              errorText: _error,
              prefixIcon: const Icon(Icons.local_offer_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: FilledButton.tonal(
            onPressed: _apply,
            child: const Text('Apply'),
          ),
        ),
      ],
    );

    if (codes.isEmpty) return field;

    // Доступные промокоды — применяются одним нажатием.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        const SizedBox(height: 8),
        const Text('Доступные промокоды:',
            style: TextStyle(fontSize: 13)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final code in codes)
              ActionChip(
                avatar: const Icon(Icons.local_offer_rounded, size: 18),
                label: Text(code),
                onPressed: () {
                  _controller.text = code;
                  _apply();
                },
              ),
          ],
        ),
      ],
    );
  }
}
