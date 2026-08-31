import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

class JamPlusMark extends StatelessWidget {
  const JamPlusMark({super.key, this.size = 28, this.color, this.badgeColor});

  final double size;
  final Color? color;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return CustomPaint(
      size: Size.square(size),
      painter: _JamPlusMarkPainter(
        glyphColor: color ?? colors.primary,
        badgeColor: badgeColor ?? colors.secondary,
        badgeGlyphColor: colors.surface,
      ),
    );
  }
}

class JamPlusLogo extends StatelessWidget {
  const JamPlusLogo({super.key, this.size = 96, this.borderRadius});

  final double size;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(borderRadius ?? size * 0.1875),
      ),
      padding: EdgeInsets.all(size * 0.12),
      child: CustomPaint(
        painter: _JamPlusMarkPainter(
          glyphColor: colors.onPrimary,
          badgeColor: colors.onPrimary,
          badgeGlyphColor: colors.primary,
        ),
      ),
    );
  }
}

class _JamPlusMarkPainter extends CustomPainter {
  _JamPlusMarkPainter({
    required this.glyphColor,
    required this.badgeColor,
    required this.badgeGlyphColor,
  });

  final Color glyphColor;
  final Color badgeColor;
  final Color badgeGlyphColor;

  static const double _referenceExtent = 1024;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / _referenceExtent;
    canvas.save();
    canvas.scale(scale);

    final Paint clockStroke = Paint()
      ..color = glyphColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 48
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(512, 512), 260, clockStroke);

    final Paint handStroke = Paint()
      ..color = glyphColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 44
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(512, 512), const Offset(659, 427), handStroke);
    canvas.drawLine(const Offset(512, 512), const Offset(417, 457), handStroke);

    final Paint centerDot = Paint()..color = glyphColor;
    canvas.drawCircle(const Offset(512, 512), 30, centerDot);

    final Paint badgeFill = Paint()..color = badgeColor;
    canvas.drawCircle(const Offset(740, 740), 130, badgeFill);

    final Paint badgeGlyph = Paint()..color = badgeGlyphColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(680, 723, 120, 34),
        const Radius.circular(17),
      ),
      badgeGlyph,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(723, 680, 34, 120),
        const Radius.circular(17),
      ),
      badgeGlyph,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _JamPlusMarkPainter oldDelegate) {
    return oldDelegate.glyphColor != glyphColor ||
        oldDelegate.badgeColor != badgeColor ||
        oldDelegate.badgeGlyphColor != badgeGlyphColor;
  }
}
