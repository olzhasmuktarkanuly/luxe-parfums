/// Деньги в магазине — в тенге (₸).
class Money {
  const Money._();

  /// fakestoreapi.com отдаёт цены в долларах — переводим по фиксированному курсу.
  static const double kztPerUsd = 500;

  /// 89990 -> "89 990 ₸" (пробел между тысячами, без копеек).
  static String tenge(double amount) {
    final negative = amount < 0;
    final digits = amount.abs().round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      // Пробел перед каждой группой из трёх цифр (считая с конца).
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return '${negative ? '−' : ''}$buffer ₸';
  }

  /// Округление до целого тенге, чтобы не копились ошибки double.
  static double round(double amount) => amount.roundToDouble();
}
