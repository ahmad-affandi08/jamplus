import 'package:flutter_test/flutter_test.dart';
import 'package:jamplus/core/formatting/duration_formatter.dart';

void main() {
  test('memformat durasi singkat', () {
    expect(DurationFormatter.short(363), '6 jam 3 menit');
    expect(DurationFormatter.short(33), '33 menit');
    expect(DurationFormatter.short(120), '2 jam');
    expect(DurationFormatter.short(0), '0 menit');
  });

  test('memformat durasi dalam kata untuk aksesibilitas', () {
    expect(DurationFormatter.words(128), 'dua jam delapan menit');
    expect(DurationFormatter.words(60), 'satu jam');
    expect(DurationFormatter.words(45), 'empat puluh lima menit');
    expect(DurationFormatter.words(10), 'sepuluh menit');
    expect(DurationFormatter.words(15), 'lima belas menit');
  });
}
