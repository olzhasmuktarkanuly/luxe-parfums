import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/product.dart';
import '../../services/storage_service.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final StorageService _storage;

  CartBloc(StorageService storage)
      : _storage = storage,
        super(CartState(
          items: storage.loadProducts(StorageService.keyCart) ?? const [],
        )) {
    on<AddProductEvent>(_onAdd);
    on<RemoveProductEvent>(_onRemove);
    on<ClearCartEvent>(_onClear);
  }

  void _onAdd(AddProductEvent event, Emitter<CartState> emit) {
    if (state.contains(event.product.id)) return;
    _update(emit, [...state.items, event.product]);
  }

  void _onRemove(RemoveProductEvent event, Emitter<CartState> emit) {
    _update(
      emit,
      state.items.where((p) => p.id != event.productId).toList(),
    );
  }

  void _onClear(ClearCartEvent event, Emitter<CartState> emit) {
    if (state.items.isEmpty) return;
    _update(emit, const <Product>[]);
  }

  void _update(Emitter<CartState> emit, List<Product> items) {
    emit(CartState(items: items));
    _storage.saveProducts(StorageService.keyCart, items);
  }
}
