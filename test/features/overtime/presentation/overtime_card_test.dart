import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jamplus/app/theme/app_theme.dart';
import 'package:jamplus/features/overtime/domain/entities/overtime_entry.dart';
import 'package:jamplus/features/overtime/domain/services/overtime_calculator.dart';
import 'package:jamplus/features/overtime/presentation/widgets/overtime_card.dart';

import '../../../fixtures/rate_policy_fixtures.dart';
import '../../../helpers/jakarta_test_time.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('menampilkan tanggal, keterangan, waktu, dan nominal', (
    WidgetTester tester,
  ) async {
    const OvertimeCalculator calculator = OvertimeCalculator();
    final result = calculator.calculate(
      startAt: jkt(2026, 8, 10, 17, 30),
      endAt: jkt(2026, 8, 10, 23, 33),
      policy: defaultRatePolicy(),
    );
    final OvertimeEntry entry = OvertimeEntry(
      id: 1,
      startAt: jkt(2026, 8, 10, 17, 30),
      endAt: jkt(2026, 8, 10, 23, 33),
      description: 'Antar Ibu Erica ke kantor',
      summary: result.summary,
      segments: result.segments,
      policyId: 1,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: OvertimeCard(entry: entry, onTap: () {}),
        ),
      ),
    );

    expect(find.text('Senin, 10 Agustus 2026'), findsOneWidget);
    expect(find.text('Antar Ibu Erica ke kantor'), findsOneWidget);
    expect(find.text('Rp123.750'), findsOneWidget);
    expect(find.textContaining('17:30–23:33'), findsOneWidget);
  });
}
