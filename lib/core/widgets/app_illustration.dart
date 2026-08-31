import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

enum AppIllustrationType { emptyOvertime, searchEmpty }

class AppIllustration extends StatelessWidget {
  const AppIllustration({super.key, required this.type, this.size = 96});

  final AppIllustrationType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return CustomPaint(
      size: Size.square(size),
      painter: switch (type) {
        AppIllustrationType.emptyOvertime => _EmptyOvertimePainter(
          ringColor: colors.outline,
          accentColor: colors.primary,
          accentBackground: colors.primaryContainer,
        ),
        AppIllustrationType.searchEmpty => _SearchEmptyPainter(
          ringColor: colors.outline,
          accentColor: colors.textSecondary,
        ),
      },
    );
  }
}

class _EmptyOvertimePainter extends CustomPainter {
  _EmptyOvertimePainter({
    required this.ringColor,
    required this.accentColor,
    required this.accentBackground,
  });

  final Color ringColor;
  final Color accentColor;
  final Color accentBackground;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 1024;
    canvas.save();
    canvas.scale(scale);

    final Paint dashedRing = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28
      ..strokeCap = StrokeCap.round;
    _drawDashedCircle(
      canvas,
      const Offset(460, 460),
      340,
      dashedRing,
      dashCount: 22,
    );

    final Paint handStroke = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(460, 460), const Offset(460, 330), handStroke);
    canvas.drawLine(const Offset(460, 460), const Offset(560, 460), handStroke);
    canvas.drawCircle(const Offset(460, 460), 20, Paint()..color = ringColor);

    final Paint badgeBg = Paint()..color = accentBackground;
    canvas.drawCircle(const Offset(730, 730), 148, badgeBg);
    final Paint badgeGlyph = Paint()..color = accentColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(662, 712, 136, 36),
        const Radius.circular(18),
      ),
      badgeGlyph,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(712, 662, 36, 136),
        const Radius.circular(18),
      ),
      badgeGlyph,
    );

    canvas.restore();
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint, {
    required int dashCount,
  }) {
    const double gapFraction = 0.45;
    final double anglePerDash = (2 * math.pi) / dashCount;
    for (int i = 0; i < dashCount; i++) {
      final double startAngle = i * anglePerDash;
      final double sweep = anglePerDash * (1 - gapFraction);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EmptyOvertimePainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.accentBackground != accentBackground;
  }
}

class _SearchEmptyPainter extends CustomPainter {
  _SearchEmptyPainter({required this.ringColor, required this.accentColor});

  final Color ringColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 1024;
    canvas.save();
    canvas.scale(scale);

    final Paint glassStroke = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 44
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(440, 440), 260, glassStroke);
    canvas.drawLine(
      const Offset(628, 628),
      const Offset(820, 820),
      glassStroke,
    );

    final Paint markStroke = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(380, 440), const Offset(500, 440), markStroke);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SearchEmptyPainter oldDelegate) {
    return oldDelegate.ringColor != ringColor ||
        oldDelegate.accentColor != accentColor;
  }
}
