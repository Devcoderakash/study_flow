import 'package:flutter/material.dart';

/// Soft pastel sunrise + rolling hills background matching the MindfulMe hero card.
class SunriseHillsPainter extends CustomPainter {
  final bool warmVariant;

  const SunriseHillsPainter({this.warmVariant = false});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Sky gradient
    final skyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: warmVariant
            ? const [Color(0xFFFFE5B8), Color(0xFFFFF4D2), Color(0xFFDCEEE5)]
            : const [Color(0xFFFFF2CE), Color(0xFFE7F4DF), Color(0xFFCDEEE5)],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    // Sun glow
    final sunCenter = Offset(size.width * 0.78, size.height * 0.42);
    final sunGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFD86B).withValues(alpha: 0.75),
          const Color(0xFFFFE79B).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: size.width * 0.28));
    canvas.drawCircle(sunCenter, size.width * 0.28, sunGlow);

    final sunCore = Paint()..color = const Color(0xFFFFD66B).withValues(alpha: 0.9);
    canvas.drawCircle(sunCenter, size.height * 0.17, sunCore);

    // Back hill
    final backHill = Path()
      ..moveTo(0, size.height * 0.68)
      ..quadraticBezierTo(size.width * 0.28, size.height * 0.46, size.width * 0.56, size.height * 0.66)
      ..quadraticBezierTo(size.width * 0.80, size.height * 0.82, size.width, size.height * 0.54)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()
        ..color = warmVariant
            ? const Color(0xFFB4AEE8).withValues(alpha: 0.55)
            : const Color(0xFF9CD9C8).withValues(alpha: 0.65),
    );

    // Front hill
    final frontHill = Path()
      ..moveTo(0, size.height * 0.80)
      ..quadraticBezierTo(size.width * 0.22, size.height * 0.66, size.width * 0.48, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.78, size.height * 0.92, size.width, size.height * 0.70)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      frontHill,
      Paint()
        ..color = warmVariant
            ? const Color(0xFF7BC8B2).withValues(alpha: 0.75)
            : const Color(0xFF5CB89E).withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(covariant SunriseHillsPainter oldDelegate) =>
      oldDelegate.warmVariant != warmVariant;
}

/// Small multi-petal pastel lotus/book brand mark.
class MindfulBrandMark extends StatelessWidget {
  final double size;
  const MindfulBrandMark({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LotusMarkPainter()),
    );
  }
}

class _LotusMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.76;

    void drawPetal(double angle, Color color, double length, double width) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(angle);
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-width, -length * 0.5, 0, -length)
        ..quadraticBezierTo(width, -length * 0.5, 0, 0);
      canvas.drawPath(path, Paint()..color = color);
      canvas.restore();
    }

    drawPetal(-0.58, const Color(0xFFF39C7B), size.height * 0.58, size.width * 0.24);
    drawPetal(0.58, const Color(0xFF66C7A6), size.height * 0.58, size.width * 0.24);
    drawPetal(0, const Color(0xFF1B5E5A), size.height * 0.68, size.width * 0.25);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

enum StudyMood { great, good, okay, low, tired }

class MoodFaceBadge extends StatelessWidget {
  final StudyMood mood;
  final double size;
  final bool selected;

  const MoodFaceBadge({
    super.key,
    required this.mood,
    this.size = 44,
    this.selected = false,
  });

  Color get _bgColor {
    switch (mood) {
      case StudyMood.great:
        return const Color(0xFF9BE48F);
      case StudyMood.good:
        return const Color(0xFFCDEFA0);
      case StudyMood.okay:
        return const Color(0xFFFFE08A);
      case StudyMood.low:
        return const Color(0xFFFFB599);
      case StudyMood.tired:
        return const Color(0xFFCBBDFB);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _bgColor,
        shape: BoxShape.circle,
        border: selected
            ? Border.all(color: const Color(0xFF1B5E5A), width: 2.5)
            : null,
        boxShadow: selected
            ? [
                BoxShadow(
                  color: const Color(0xFF1B5E5A).withValues(alpha: 0.22),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: CustomPaint(painter: _MoodFacePainter(mood: mood)),
    );
  }
}

class _MoodFacePainter extends CustomPainter {
  final StudyMood mood;
  const _MoodFacePainter({required this.mood});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = const Color(0xFF1D2B29)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final fill = Paint()..color = const Color(0xFF1D2B29);
    final lx = size.width * 0.36;
    final rx = size.width * 0.64;
    final ey = size.height * 0.41;

    // Eyes
    if (mood == StudyMood.tired) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(lx, ey), width: 8, height: 6),
        0,
        3.14,
        false,
        stroke,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(rx, ey), width: 8, height: 6),
        0,
        3.14,
        false,
        stroke,
      );
    } else {
      canvas.drawCircle(Offset(lx, ey), 2.1, fill);
      canvas.drawCircle(Offset(rx, ey), 2.1, fill);
    }

    // Mouth
    final my = size.height * 0.62;
    switch (mood) {
      case StudyMood.great:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(size.width / 2, my - 2), width: 15, height: 12),
          0.15,
          2.84,
          false,
          stroke,
        );
        break;
      case StudyMood.good:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(size.width / 2, my - 2), width: 12, height: 8),
          0.2,
          2.74,
          false,
          stroke,
        );
        break;
      case StudyMood.okay:
        canvas.drawLine(
          Offset(size.width * 0.40, my + 1),
          Offset(size.width * 0.60, my + 1),
          stroke,
        );
        break;
      case StudyMood.low:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(size.width / 2, my + 5), width: 12, height: 8),
          3.34,
          2.74,
          false,
          stroke,
        );
        break;
      case StudyMood.tired:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(size.width / 2, my + 2), width: 6, height: 4.5),
          stroke,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _MoodFacePainter oldDelegate) =>
      oldDelegate.mood != mood;
}
