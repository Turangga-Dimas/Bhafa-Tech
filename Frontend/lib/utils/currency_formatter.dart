import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String formatRupiah(num number) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return currencyFormat.format(number);
  }
}
