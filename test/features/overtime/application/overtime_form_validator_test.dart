import 'package:flutter_test/flutter_test.dart';
import 'package:jamplus/features/overtime/application/validators/overtime_form_validator.dart';

import '../../../helpers/jakarta_test_time.dart';

void main() {
  const OvertimeFormValidator validator = OvertimeFormValidator();

  test('kebutuhan kosong menghasilkan pesan yang jelas', () {
    final result = validator.validate(
      description: '   ',
      startAt: jkt(2024, 1, 1, 17, 30),
      endAt: jkt(2024, 1, 1, 23, 33),
    );
    expect(result.isValid, isFalse);
    expect(result.descriptionError, 'Tulis kebutuhan lemburnya dulu.');
  });

  test('durasi nol menghasilkan pesan yang jelas', () {
    final result = validator.validate(
      description: 'Antar Ibu Erica ke kantor',
      startAt: jkt(2024, 1, 1, 17, 30),
      endAt: jkt(2024, 1, 1, 17, 30),
    );
    expect(result.isValid, isFalse);
    expect(result.timeError, 'Jam selesai harus setelah jam mulai.');
  });

  test('durasi lebih dari 24 jam menghasilkan pesan yang jelas', () {
    final result = validator.validate(
      description: 'Antar Ibu Erica ke kantor',
      startAt: jkt(2024, 1, 1, 8, 0),
      endAt: jkt(2024, 1, 2, 8, 1),
    );
    expect(result.isValid, isFalse);
    expect(
      result.timeError,
      'Satu catatan maksimal 24 jam. Pisahkan menjadi dua catatan.',
    );
  });

  test('data valid tidak menghasilkan pesan error', () {
    final result = validator.validate(
      description: 'Antar Ibu Erica ke kantor',
      startAt: jkt(2024, 1, 1, 17, 30),
      endAt: jkt(2024, 1, 1, 23, 33),
    );
    expect(result.isValid, isTrue);
    expect(result.descriptionError, isNull);
    expect(result.timeError, isNull);
  });
}
