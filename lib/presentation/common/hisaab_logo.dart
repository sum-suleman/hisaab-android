import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The Hisaab logo mark: PNG asset with a painted fallback for tests.
class HisaabLogoMark extends StatelessWidget {
  const HisaabLogoMark({super.key, this.size = 40, this.glow = false});

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final mark = Image.asset(
      'assets/images/hisaab_logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return CustomPaint(
          size: Size.square(size),
          painter: const _LogoMarkPainter(),
        );
      },
    );
    if (!glow) {
      return Semantics(label: 'Hisaab logo', child: mark);
    }
    return Semantics(
      label: 'Hisaab logo',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 28 / 96),
          boxShadow: HisaabShadows.glow(context.hc.primary),
        ),
        child: mark,
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 96);

    final tile = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, 96, 96),
      const Radius.circular(28),
    );
    canvas.drawRRect(
      tile,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(10, 4),
          const Offset(88, 94),
          const <Color>[Color(0xFF4CC7B0), Color(0xFF1B7F72)],
        ),
    );

    final white = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(25, 24, 12, 48),
        const Radius.circular(6),
      ),
      white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(59, 24, 12, 48),
        const Radius.circular(6),
      ),
      white,
    );

    canvas.drawLine(
      const Offset(33, 59),
      const Offset(63, 39),
      Paint()
        ..color = const Color(0xFFC8F2E7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Horizontal lockup: logo mark + "Hisaab" wordmark.
class HisaabLockup extends StatelessWidget {
  const HisaabLockup({super.key, this.markSize = 44, this.textColor});

  final double markSize;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final fontSize = markSize * 0.77;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        HisaabLogoMark(size: markSize),
        SizedBox(width: markSize * 0.27),
        Text(
          'Hisaab',
          style: TextStyle(
            fontFamily: HisaabTextStyles.fontFamily,
            fontFamilyFallback: HisaabTextStyles.fontFallback,
            fontWeight: FontWeight.w800,
            fontSize: fontSize,
            letterSpacing: -0.03 * fontSize,
            color: textColor ?? context.hc.text,
          ),
        ),
      ],
    );
  }
}