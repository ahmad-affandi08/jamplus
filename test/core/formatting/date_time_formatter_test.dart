import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jamplus/core/formatting/date_time_formatter.dart';

import '../../helpers/jakarta_test_time.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  test('memformat tanggal lengkap dengan nama hari', () {
    expect(
      DateTimeFormatter.fullDate(jkt(2026, 8, 10)),
      'Senin, 10 Agustus 2026',
    );
  });

  test('memformat jam 24 jam', () {
    expect(DateTimeFormatter.time(jkt(2026, 8, 10, 17, 30)), '17:30');
  });

  test('rentang waktu normal tanpa label besok', () {
    expect(
      DateTimeFormatter.timeRange(
        jkt(2026, 8, 10, 17, 30),
        jkt(2026, 8, 10, 23, 33),
      ),
      '17:30–23:33',
    );
  });

  test('rentang waktu lintas tengah malam menampilkan label besok', () {
    expect(
      DateTimeFormatter.timeRange(
        jkt(2026, 8, 5, 22, 0),
        jkt(2026, 8, 6, 0, 8),
      ),
      '22:00–00:08 besok',
    );
  });

  test('isNextDay mendeteksi pergantian hari', () {
    expect(
      DateTimeFormatter.isNextDay(
        jkt(2026, 8, 5, 22, 0),
        jkt(2026, 8, 6, 0, 8),
      ),
      isTrue,
    );
    expect(
      DateTimeFormatter.isNextDay(
        jkt(2026, 8, 5, 17, 30),
        jkt(2026, 8, 5, 23, 33),
      ),
      isFalse,
    );
  });
}
