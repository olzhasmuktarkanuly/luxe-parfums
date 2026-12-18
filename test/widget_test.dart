import 'package:luxe_parfums/blocs/loyalty/loyalty_state.dart';
import 'package:luxe_parfums/models/checkout_quote.dart';
import 'package:luxe_parfums/models/loyalty_tier.dart';
import 'package:luxe_parfums/models/product.dart';
import 'package:luxe_parfums/models/promo_code.dart';
import 'package:luxe_parfums/services/auth_service.dart';
import 'package:luxe_parfums/services/secure_storage_service.dart';
import 'package:luxe_parfums/services/deep_link_service.dart';
import 'package:luxe_parfums/utils/money.dart';
import 'package:luxe_parfums/widgets/loyalty_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LoyaltyTier', () {
    test('уровень по сумме покупок', () {
      expect(LoyaltyTier.fromSpent(0), LoyaltyTier.bronze);
      expect(LoyaltyTier.fromSpent(149999), LoyaltyTier.bronze);
      expect(LoyaltyTier.fromSpent(150000), LoyaltyTier.silver);
      expect(LoyaltyTier.fromSpent(400000), LoyaltyTier.gold);
      expect(LoyaltyTier.fromSpent(1000000), LoyaltyTier.platinum);
      expect(LoyaltyTier.platinum.next, isNull);
    });
  });

  group('CheckoutQuote', () {
    test('скидка уровня, промокод, кэшбэк', () {
      final quote = CheckoutQuote.calculate(
        subtotal: 100000,
        tier: LoyaltyTier.gold, // −10%, кэшбэк 5%
        promo: PromoCode.find('narxoz10'), // −10%
        cashbackBalance: 5000,
        useCashback: true,
      );
      expect(quote.tierDiscount, 10000); // 100 000 * 10%
      expect(quote.promoDiscount, 9000); // 90 000 * 10%
      expect(quote.cashbackUsed, 5000);
      expect(quote.total, 76000); // 100 000 - 10 000 - 9 000 - 5 000
      expect(quote.cashbackEarned, 3800); // 76 000 * 5%
    });

    test('кэшбэк не может быть больше суммы к оплате', () {
      final quote = CheckoutQuote.calculate(
        subtotal: 1000,
        tier: LoyaltyTier.bronze,
        cashbackBalance: 5000,
        useCashback: true,
      );
      expect(quote.cashbackUsed, 1000);
      expect(quote.total, 0);
    });
  });

  test('Product.fromJson: целая цена из JSON становится double', () {
    final product = Product.fromJson({'id': 7, 'title': 'Test', 'price': 120});
    expect(product.price, 120.0);
    expect(product.price, isA<double>());
    expect(product.id, '7');
  });

  test('Money.tenge: формат цены в тенге', () {
    expect(Money.tenge(89990), '89 990 ₸');
    expect(Money.tenge(1250000), '1 250 000 ₸');
    expect(Money.tenge(500), '500 ₸');
  });

  test('LoyaltyState переживает сохранение в JSON', () {
    const state = LoyaltyState(
      totalSpent: 450000,
      cashbackBalance: 1250,
      usedPromoCodes: {'NARXOZ10'},
    );
    final restored = LoyaltyState.fromJson(state.toJson());
    expect(restored.totalSpent, 450000);
    expect(restored.tier, LoyaltyTier.gold);
    expect(restored.usedPromoCodes, contains('NARXOZ10'));
    expect(restored.availablePromoCodes, isNot(contains('NARXOZ10')));
  });

  test('deep link с промокодом', () {
    expect(
      DeepLinkService.promoCodeFromUri(Uri.parse('narxoz://store/promo/LUXE15')),
      'LUXE15',
    );
    expect(
      DeepLinkService.productIdFromUri(Uri.parse('narxoz://store/product/3')),
      '3',
    );
    expect(DeepLinkService.promoCodeFromUri(Uri.parse('https://x.com/promo/A')),
        isNull);
  });

  testWidgets('LoyaltyCard показывает уровень и остаток до следующего',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LoyaltyCard(state: LoyaltyState(totalSpent: 100000))),
      ),
    );
    expect(find.text('Bronze member'), findsOneWidget);
    expect(find.text('Ещё 50 000 ₸ до Silver'), findsOneWidget);
  });

  group('AuthService (вход без сервера)', () {
    const auth = AuthService(SecureStorageService());

    test('демо-аккаунт входит', () async {
      final user = await auth.signIn(' Student@Narxoz.kz ', '123456');
      expect(user.email, 'student@narxoz.kz');
      expect(user.displayName, 'Student');
    });

    test('неверный пароль -> AuthFailure', () {
      expect(auth.signIn('student@narxoz.kz', 'wrong'),
          throwsA(isA<AuthFailure>()));
    });
  });
}
