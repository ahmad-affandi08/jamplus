import 'package:flutter/material.dart';

class AppTypography {
  const AppTypography._();

  static const String fontFeatureTabularFigures = 'tnum';

  static TextStyle displayAmount(Color color) {
    return TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle headline(Color color) {
    return TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: color);
  }

  static TextStyle title(Color color) {
    return TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: color);
  }

  static TextStyle body(Color color) {
    return TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: color);
  }

  static TextStyle bodySmall(Color color) {
    return TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: color);
  }

  static TextStyle label(Color color) {
    return TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color);
  }

  static TextStyle caption(Color color) {
    return TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color);
  }
}
