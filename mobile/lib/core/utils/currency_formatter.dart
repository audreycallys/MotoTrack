import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  // DOLLAR
  static const double exchangeRate = 16000;
  static final NumberFormat _dollar = NumberFormat.currency(
    locale: 'en_US',
    symbol: '\$',
    decimalDigits: 2,
  );

  static String format(num? amount) {
    if (amount == null || !amount.isFinite) {
      return '-';
    }

    double dollar = amount / exchangeRate;

    print('TEST DOLLAR: $amount menjadi $dollar');

    return _dollar.format(dollar);
  }

  // RUPIAH
  // static final NumberFormat _wholeRupiah = NumberFormat.currency(
  //   locale: 'id_ID',
  //   symbol: 'Rp ',
  //   decimalDigits: 0,
  // );

  // static final NumberFormat _decimalRupiah = NumberFormat.currency(
  //   locale: 'id_ID',
  //   symbol: 'Rp ',
  //   decimalDigits: 2,
  // );

  // static String format(num? amount) {
  //   if (amount == null || !amount.isFinite) {
  //     return '-';
  //   }

  //   if (amount == amount.truncate()) {
  //     return _wholeRupiah.format(amount);
  //   }

  //   return _decimalRupiah.format(amount);
  // }
}
