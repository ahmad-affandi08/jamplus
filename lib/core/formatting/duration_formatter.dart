class DurationFormatter {
  const DurationFormatter._();

  static const List<String> _ones = [
    'nol',
    'satu',
    'dua',
    'tiga',
    'empat',
    'lima',
    'enam',
    'tujuh',
    'delapan',
    'sembilan',
  ];

  static String short(int totalMinutes) {
    final int hours = totalMinutes ~/ 60;
    final int minutes = totalMinutes % 60;
    if (hours == 0) {
      return '$minutes menit';
    }
    if (minutes == 0) {
      return '$hours jam';
    }
    return '$hours jam $minutes menit';
  }

  static String words(int totalMinutes) {
    final int hours = totalMinutes ~/ 60;
    final int minutes = totalMinutes % 60;
    if (hours == 0) {
      return '${_wordsForNumber(minutes)} menit';
    }
    if (minutes == 0) {
      return '${_wordsForNumber(hours)} jam';
    }
    return '${_wordsForNumber(hours)} jam ${_wordsForNumber(minutes)} menit';
  }

  static String _wordsForNumber(int number) {
    if (number < 10) {
      return _ones[number];
    }
    if (number < 20) {
      if (number == 10) {
        return 'sepuluh';
      }
      if (number == 11) {
        return 'sebelas';
      }
      return '${_ones[number - 10]} belas';
    }
    if (number < 100) {
      final int tens = number ~/ 10;
      final int rest = number % 10;
      final String tensWord = tens == 1 ? 'sepuluh' : '${_ones[tens]} puluh';
      return rest == 0 ? tensWord : '$tensWord ${_ones[rest]}';
    }
    final int hundreds = number ~/ 100;
    final int rest = number % 100;
    final String hundredsWord = hundreds == 1
        ? 'seratus'
        : '${_ones[hundreds]} ratus';
    return rest == 0 ? hundredsWord : '$hundredsWord ${_wordsForNumber(rest)}';
  }
}
