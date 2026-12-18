import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/checkout_quote.dart';
import '../../models/order.dart';
import '../../models/product.dart';
import '../../models/promo_code.dart';
import '../../services/storage_service.dart';
import 'loyalty_state.dart';

/// Результат ввода промокода — экран показывает по нему нужное сообщение.
enum PromoResult { applied, unknown, alreadyUsed }

/// Программа лояльности: уровни, кэшбэк, промокоды и история заказов.
/// Всё хранится на диске (SharedPreferences + JSON), поэтому переживает
/// тест «Kill App & Restart».
class LoyaltyCubit extends Cubit<LoyaltyState> {
  final StorageService _storage;

  LoyaltyCubit(StorageService storage)
      : _storage = storage,
        super(_restore(storage));

  /// Восстанавливаем состояние с диска при запуске.
  static LoyaltyState _restore(StorageService storage) {
    final json = storage.loadLoyalty();
    return json == null ? const LoyaltyState() : LoyaltyState.fromJson(json);
  }

  /// Выход из аккаунта: очищаем бонусы и историю заказов.
  void reset() {
    emit(const LoyaltyState());
    _storage.saveLoyalty(const LoyaltyState().toJson());
  }

  PromoResult applyPromo(String rawCode) {
    final promo = PromoCode.find(rawCode);
    if (promo == null) return PromoResult.unknown;
    if (state.usedPromoCodes.contains(promo.code)) {
      return PromoResult.alreadyUsed;
    }
    emit(state.copyWith(activePromo: promo));
    return PromoResult.applied;
  }

  void removePromo() => emit(state.copyWith(clearPromo: true));

  /// Расчёт для экрана корзины (ничего не меняет в состоянии).
  CheckoutQuote quoteFor(List<Product> items, {required bool useCashback}) {
    final subtotal = items.fold<double>(0, (sum, p) => sum + p.price);
    return CheckoutQuote.calculate(
      subtotal: subtotal,
      tier: state.tier,
      promo: state.activePromo,
      cashbackBalance: state.cashbackBalance,
      useCashback: useCashback,
    );
  }

  /// Оформление заказа: считаем сумму, обновляем баланс и уровень,
  /// добавляем заказ в историю и сохраняем на диск.
  Order checkout(List<Product> items, {required bool useCashback}) {
    final quote = quoteFor(items, useCashback: useCashback);
    final promo = state.activePromo;

    final order = Order(
      id: 'LP-${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      titles: items.map((p) => p.title).toList(),
      subtotal: quote.subtotal,
      discount: quote.tierDiscount + quote.promoDiscount,
      cashbackUsed: quote.cashbackUsed,
      total: quote.total,
      cashbackEarned: quote.cashbackEarned,
      promoCode: promo?.code,
      tierTitle: state.tier.title,
    );

    // Новый объект состояния и новые коллекции (старые не мутируем),
    // иначе Equatable посчитает состояние тем же и экран не обновится.
    final newState = LoyaltyState(
      totalSpent: state.totalSpent + quote.total,
      cashbackBalance:
          state.cashbackBalance - quote.cashbackUsed + quote.cashbackEarned,
      orders: [order, ...state.orders],
      usedPromoCodes: {
        ...state.usedPromoCodes,
        if (promo != null) promo.code,
      },
    );

    emit(newState);
    _storage.saveLoyalty(newState.toJson());
    return order;
  }
}
