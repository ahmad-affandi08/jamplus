import 'package:intl/intl.dart';

class CurrencyFormatter {
  const CurrencyFormatter._();

  static final NumberFormat _rupiah = NumberFormat.decimalPattern('id_ID');

  static String rupiah(int amount) {
    return 'Rp${_rupiah.format(amount)}';
  }

  static String rupiahPerHour(int amount) {
    return '${rupiah(amount)} per jam';
  }
}
