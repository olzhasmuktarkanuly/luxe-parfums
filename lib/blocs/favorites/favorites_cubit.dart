import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/product.dart';
import '../../services/storage_service.dart';

/// Избранное. Состояние — просто список товаров.
/// Раньше был глобальный ValueNotifier, теперь избранное живёт
/// в общем хранилище (BLoC), как корзина и лояльность.
class FavoritesCubit extends Cubit<List<Product>> {
  final StorageService _storage;

  FavoritesCubit(StorageService storage)
      : _storage = storage,
        super(storage.loadProducts(StorageService.keyFavorites) ?? const []);

  bool isFavorite(String productId) => state.any((p) => p.id == productId);

  void toggle(Product product) {
    // Всегда создаём НОВЫЙ список: старый не мутируем,
    // иначе BLoC сравнит старое и новое состояние, решит что они равны
    // и не перерисует экраны.
    final updated = isFavorite(product.id)
        ? state.where((p) => p.id != product.id).toList()
        : [...state, product];
    emit(updated);
    _storage.saveProducts(StorageService.keyFavorites, updated);
  }
}
