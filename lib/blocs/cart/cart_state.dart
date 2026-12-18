import 'package:equatable/equatable.dart';
import '../../models/product.dart';

class CartState extends Equatable {
  final List<Product> items;

  const CartState({this.items = const []});

  double get totalPrice => items.fold<double>(0, (sum, p) => sum + p.price);

  int get count => items.length;

  bool contains(String productId) => items.any((p) => p.id == productId);

  @override
  List<Object?> get props => [items];
}
