import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jamplus/core/formatting/currency_formatter.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('memformat nominal Rupiah tanpa desimal dengan pemisah ribuan', () {
    expect(CurrencyFormatter.rupiah(123750), 'Rp123.750');
    expect(CurrencyFormatter.rupiah(0), 'Rp0');
    expect(CurrencyFormatter.rupiah(50000), 'Rp50.000');
    expect(CurrencyFormatter.rupiah(1245750), 'Rp1.245.750');
  });

  test('memformat tarif per jam', () {
    expect(CurrencyFormatter.rupiahPerHour(20000), 'Rp20.000 per jam');
  });
}
