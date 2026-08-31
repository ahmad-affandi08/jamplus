import 'package:flutter_test/flutter_test.dart';
import 'package:jamplus/features/overtime/domain/services/overtime_calculation_exception.dart';
import 'package:jamplus/features/overtime/domain/services/overtime_calculator.dart';
import 'package:jamplus/features/settings/domain/entities/rate_policy.dart';

import '../../../fixtures/rate_policy_fixtures.dart';
import '../../../helpers/jakarta_test_time.dart';

void main() {
  final OvertimeCalculator calculator = const OvertimeCalculator();
  final RatePolicy policy = defaultRatePolicy();

  group('Contoh perhitungan PRD bagian 5', () {
    test('Senin, 17:30–23:33 menghasilkan Rp123.750', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 1, 17, 30),
        endAt: jkt(2024, 1, 1, 23, 33),
        policy: policy,
      );

      expect(result.summary.actualMinutes, 363);
      expect(result.summary.paidMinutes, 363);
      expect(result.summary.unpaidMinutes, 0);
      expect(result.summary.totalAmount.amountRupiah, 123750);
      expect(result.segments.length, 2);
      expect(result.segments[0].minutes, 330);
      expect(result.segments[0].hourlyRate, 20000);
      expect(result.segments[1].minutes, 33);
      expect(result.segments[1].hourlyRate, 25000);
    });

    test('Rabu, 22:00–00:08 (hari berikutnya) menghasilkan Rp48.333', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 3, 22, 0),
        endAt: jkt(2024, 1, 4, 0, 8),
        policy: policy,
      );

      expect(result.summary.actualMinutes, 128);
      expect(result.summary.paidMinutes, 128);
      expect(result.summary.totalAmount.amountRupiah, 48333);
      expect(result.segments[0].minutes, 60);
      expect(result.segments[0].hourlyRate, 20000);
      expect(result.segments[1].minutes, 68);
      expect(result.segments[1].hourlyRate, 25000);
    });

    test('Sabtu, 12:00–23:57 menghasilkan Rp203.750', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 6, 12, 0),
        endAt: jkt(2024, 1, 6, 23, 57),
        policy: policy,
      );

      expect(result.summary.actualMinutes, 717);
      expect(result.summary.unpaidMinutes, 120);
      expect(result.summary.paidMinutes, 597);
      expect(result.summary.totalAmount.amountRupiah, 203750);
    });

    test('Minggu, 08:11–22:12 menghasilkan Rp350.417', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 7, 8, 11),
        endAt: jkt(2024, 1, 7, 22, 12),
        policy: policy,
      );

      expect(result.summary.actualMinutes, 841);
      expect(result.summary.paidMinutes, 841);
      expect(result.summary.unpaidMinutes, 0);
      expect(result.summary.totalAmount.amountRupiah, 350417);
    });
  });

  group('Kriteria penerimaan PRD bagian 13', () {
    test('Sabtu 12:00–18:30 menghasilkan 6 jam 30 menit aktual, '
        '4 jam 30 menit dibayar, dan Rp90.000', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 6, 12, 0),
        endAt: jkt(2024, 1, 6, 18, 30),
        policy: policy,
      );

      expect(result.summary.actualMinutes, 390);
      expect(result.summary.paidMinutes, 270);
      expect(result.summary.unpaidMinutes, 120);
      expect(result.summary.totalAmount.amountRupiah, 90000);
    });

    test('Minggu dihitung Rp25.000/jam sejak waktu mulai', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 7, 10, 0),
        endAt: jkt(2024, 1, 7, 12, 0),
        policy: policy,
      );

      expect(result.summary.paidMinutes, 120);
      expect(result.summary.unpaidMinutes, 0);
      expect(result.summary.totalAmount.amountRupiah, 50000);
    });

    test(
      'Senin–Jumat 06:00–08:00 menghasilkan 120 menit dibayar dan Rp50.000',
      () {
        final result = calculator.calculate(
          startAt: jkt(2024, 1, 1, 6, 0),
          endAt: jkt(2024, 1, 1, 8, 0),
          policy: policy,
        );

        expect(result.summary.paidMinutes, 120);
        expect(result.summary.totalAmount.amountRupiah, 50000);
      },
    );

    test('Senin–Jumat sebelum 17:30 tidak dibayar kecuali rentang pagi', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 1, 9, 0),
        endAt: jkt(2024, 1, 1, 10, 0),
        policy: policy,
      );

      expect(result.summary.paidMinutes, 0);
      expect(result.summary.unpaidMinutes, 60);
      expect(result.summary.totalAmount.amountRupiah, 0);
      expect(result.segments.single.reason, 'Di luar jam lembur yang dibayar');
    });
  });

  group('Batas waktu tepat dan satu menit di sekitarnya', () {
    test('05:59–06:00 Senin tidak dibayar', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 1, 5, 59),
        endAt: jkt(2024, 1, 1, 6, 0),
        policy: policy,
      );
      expect(result.summary.paidMinutes, 0);
    });

    test('06:00–06:01 Senin dibayar tarif tinggi', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 1, 6, 0),
        endAt: jkt(2024, 1, 1, 6, 1),
        policy: policy,
      );
      expect(result.summary.paidMinutes, 1);
      expect(result.segments.single.hourlyRate, 25000);
    });

    test('07:59–08:00 Senin masih dibayar, 08:00–08:01 tidak', () {
      final resultBefore = calculator.calculate(
        startAt: jkt(2024, 1, 1, 7, 59),
        endAt: jkt(2024, 1, 1, 8, 0),
        policy: policy,
      );
      final resultAfter = calculator.calculate(
        startAt: jkt(2024, 1, 1, 8, 0),
        endAt: jkt(2024, 1, 1, 8, 1),
        policy: policy,
      );
      expect(resultBefore.summary.paidMinutes, 1);
      expect(resultAfter.summary.paidMinutes, 0);
    });

    test('13:59–14:00 Sabtu tidak dibayar, 14:00–14:01 dibayar', () {
      final resultBefore = calculator.calculate(
        startAt: jkt(2024, 1, 6, 13, 59),
        endAt: jkt(2024, 1, 6, 14, 0),
        policy: policy,
      );
      final resultAfter = calculator.calculate(
        startAt: jkt(2024, 1, 6, 14, 0),
        endAt: jkt(2024, 1, 6, 14, 1),
        policy: policy,
      );
      expect(resultBefore.summary.paidMinutes, 0);
      expect(resultAfter.summary.paidMinutes, 1);
      expect(resultAfter.segments.single.hourlyRate, 20000);
    });

    test('17:29–17:30 Senin tidak dibayar, 17:30–17:31 dibayar', () {
      final resultBefore = calculator.calculate(
        startAt: jkt(2024, 1, 1, 17, 29),
        endAt: jkt(2024, 1, 1, 17, 30),
        policy: policy,
      );
      final resultAfter = calculator.calculate(
        startAt: jkt(2024, 1, 1, 17, 30),
        endAt: jkt(2024, 1, 1, 17, 31),
        policy: policy,
      );
      expect(resultBefore.summary.paidMinutes, 0);
      expect(resultAfter.summary.paidMinutes, 1);
      expect(resultAfter.segments.single.hourlyRate, 20000);
    });

    test('22:59–23:00 tarif normal, 23:00–23:01 tarif tinggi (Senin)', () {
      final resultBefore = calculator.calculate(
        startAt: jkt(2024, 1, 1, 22, 59),
        endAt: jkt(2024, 1, 1, 23, 0),
        policy: policy,
      );
      final resultAfter = calculator.calculate(
        startAt: jkt(2024, 1, 1, 23, 0),
        endAt: jkt(2024, 1, 1, 23, 1),
        policy: policy,
      );
      expect(resultBefore.segments.single.hourlyRate, 20000);
      expect(resultAfter.segments.single.hourlyRate, 25000);
    });

    test('22:59–23:00 tarif normal, 23:00–23:01 tarif tinggi (Sabtu)', () {
      final resultBefore = calculator.calculate(
        startAt: jkt(2024, 1, 6, 22, 59),
        endAt: jkt(2024, 1, 6, 23, 0),
        policy: policy,
      );
      final resultAfter = calculator.calculate(
        startAt: jkt(2024, 1, 6, 23, 0),
        endAt: jkt(2024, 1, 6, 23, 1),
        policy: policy,
      );
      expect(resultBefore.segments.single.hourlyRate, 20000);
      expect(resultAfter.segments.single.hourlyRate, 25000);
    });

    test('23:59–00:00 lanjut ke hari berikutnya tetap tarif tinggi', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 1, 23, 59),
        endAt: jkt(2024, 1, 2, 0, 1),
        policy: policy,
      );
      expect(result.summary.paidMinutes, 2);
      expect(result.segments.every((s) => s.hourlyRate == 25000), isTrue);
    });
  });

  group('Sesi melewati tengah malam, akhir bulan, dan tahun kabisat', () {
    test('Kamis 29 Februari 2024 (kabisat) lanjut ke 1 Maret 2024', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 2, 29, 23, 30),
        endAt: jkt(2024, 3, 1, 0, 15),
        policy: policy,
      );
      expect(result.summary.actualMinutes, 45);
      expect(result.summary.paidMinutes, 45);
      expect(result.summary.totalAmount.amountRupiah, 18750);
    });

    test('Selasa 31 Desember 2024 lanjut ke tahun baru 2025', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 12, 31, 23, 0),
        endAt: jkt(2025, 1, 1, 1, 0),
        policy: policy,
      );
      expect(result.summary.actualMinutes, 120);
      expect(result.summary.paidMinutes, 120);
      expect(result.summary.totalAmount.amountRupiah, 50000);
    });
  });

  group('Pembulatan nilai pecahan Rupiah', () {
    test('Nilai tepat 0,5 dibulatkan ke atas', () {
      final RatePolicy roundingPolicy = policy.copyWith(highRate: 30);
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 7, 8, 0),
        endAt: jkt(2024, 1, 7, 8, 1),
        policy: roundingPolicy,
      );
      expect(result.summary.totalAmount.amountRupiah, 1);
    });
  });

  group('Validasi', () {
    test('Waktu selesai sama dengan mulai ditolak', () {
      expect(
        () => calculator.calculate(
          startAt: jkt(2024, 1, 1, 8, 0),
          endAt: jkt(2024, 1, 1, 8, 0),
          policy: policy,
        ),
        throwsA(isA<InvalidOvertimeRangeException>()),
      );
    });

    test('Durasi lebih dari 24 jam ditolak', () {
      expect(
        () => calculator.calculate(
          startAt: jkt(2024, 1, 1, 8, 0),
          endAt: jkt(2024, 1, 2, 8, 1),
          policy: policy,
        ),
        throwsA(isA<InvalidOvertimeRangeException>()),
      );
    });

    test('Durasi tepat 24 jam diterima', () {
      final result = calculator.calculate(
        startAt: jkt(2024, 1, 1, 8, 0),
        endAt: jkt(2024, 1, 2, 8, 0),
        policy: policy,
      );
      expect(result.summary.actualMinutes, 24 * 60);
    });
  });
}
