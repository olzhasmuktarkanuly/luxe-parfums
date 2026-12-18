import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/cart/cart_bloc.dart';
import '../blocs/cart/cart_event.dart';
import '../models/product.dart';

class AddToCartButton extends StatelessWidget {
  final Product product;
  final double size;

  const AddToCartButton({super.key, required this.product, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final inCart =
        context.select((CartBloc bloc) => bloc.state.contains(product.id));

    return Tooltip(
      message: inCart ? 'Remove from cart' : 'Add to cart',
      child: Material(
        color: inCart ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.read<CartBloc>().add(
            inCart ? RemoveProductEvent(product.id) : AddProductEvent(product),
          ),
          child: SizedBox(
            width: size,
            height: size,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                inCart ? Icons.check_rounded : Icons.add_shopping_cart_rounded,
                key: ValueKey(inCart),
                size: size * 0.55,
                color: inCart ? Theme.of(context).colorScheme.onPrimary : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
