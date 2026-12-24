import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/pawlog_colors.dart';

/// Custom-painted PawLog paw mark supporting animated draw-in progress (0..1).
/// No external assets or third-party licences needed.
class PawMarkPainter extends CustomPainter {
  const PawMarkPainter({
    required this.color,
    this.accentColor,
    this.progress = 1.0,
  });

  final Color color;
  final Color? accentColor;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 4 toe pads pop in staggered order before the main palm pad settles.
    final toes = [
      (Offset(w * 0.22, h * 0.38), w * 0.105, h * 0.135, -0.35, 0.0),
      (Offset(w * 0.40, h * 0.21), w * 0.105, h * 0.14, -0.12, 0.12),
      (Offset(w * 0.60, h * 0.21), w * 0.105, h * 0.14, 0.12, 0.24),
      (Offset(w * 0.78, h * 0.38), w * 0.105, h * 0.135, 0.35, 0.36),
    ];

    for (final (center, rx, ry, angle, start) in toes) {
      final t = ((progress - start) / 0.42).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final scale = Curves.easeOutBack.transform(t);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      canvas.scale(scale);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2),
        paint,
      );
      canvas.restore();
    }

    // Main palm pad (rounded heart-like cushion).
    final palmT = ((progress - 0.15) / 0.55).clamp(0.0, 1.0);
    if (palmT > 0) {
      final scale = Curves.easeOutBack.transform(palmT);
      canvas.save();
      canvas.translate(w * 0.50, h * 0.66);
      canvas.scale(scale);

      final path = Path()
        ..moveTo(0, -h * 0.20)
        ..cubicTo(w * 0.18, -h * 0.20, w * 0.31, -h * 0.02, w * 0.27, h * 0.12)
        ..cubicTo(w * 0.24, h * 0.24, w * 0.11, h * 0.26, 0, h * 0.19)
        ..cubicTo(-w * 0.11, h * 0.26, -w * 0.24, h * 0.24, -w * 0.27, h * 0.12)
        ..cubicTo(-w * 0.31, -h * 0.02, -w * 0.18, -h * 0.20, 0, -h * 0.20)
        ..close();

      canvas.drawPath(path, paint);

      if (accentColor != null) {
        final highlight = Paint()
          ..color = accentColor!.withValues(alpha: 0.35)
          ..style = PaintingStyle.fill;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(-w * 0.07, -h * 0.04),
            width: w * 0.12,
            height: h * 0.08,
          ),
          highlight,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant PawMarkPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.progress != progress;
}

/// Reusable animated Paw mark widget.
class PawMark extends StatelessWidget {
  const PawMark({
    super.key,
    this.size = 64,
    this.color = PawColors.coral,
    this.accentColor = PawColors.apricot,
    this.progress = 1.0,
  });

  final double size;
  final Color color;
  final Color? accentColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: PawMarkPainter(
          color: color,
          accentColor: accentColor,
          progress: progress,
        ),
      ),
    );
  }
}

/// Onboarding / empty-state illustration: warm Apricot disc with pet paw & sparkles.
class OnboardingPetsArt extends StatelessWidget {
  const OnboardingPetsArt({super.key, this.size = 200});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PetsArtPainter(isDark: isDark),
      ),
    );
  }
}

class _PetsArtPainter extends CustomPainter {
  const _PetsArtPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    // Soft outer halo
    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.12,
      Paint()
        ..color = (isDark ? PawColors.darkSurfaceHigh : PawColors.apricotSoft),
    );

    // Main Apricot disc
    canvas.drawCircle(
      Offset(cx, cy),
      r * 0.90,
      Paint()..color = PawColors.apricot,
    );

    // Stylized sitting dog silhouette (Navy)
    final bodyPaint = Paint()..color = PawColors.navy;
    final dog = Path()
      ..moveTo(cx - r * 0.36, cy + r * 0.50)
      ..quadraticBezierTo(cx - r * 0.38, cy + r * 0.02, cx - r * 0.16, cy - r * 0.10)
      ..lineTo(cx - r * 0.24, cy - r * 0.40)
      ..quadraticBezierTo(cx - r * 0.28, cy - r * 0.55, cx - r * 0.10, cy - r * 0.48)
      ..lineTo(cx - r * 0.02, cy - r * 0.34)
      ..quadraticBezierTo(cx + r * 0.14, cy - r * 0.38, cx + r * 0.22, cy - r * 0.22)
      ..quadraticBezierTo(cx + r * 0.38, cy - r * 0.18, cx + r * 0.34, cy - r * 0.04)
      ..quadraticBezierTo(cx + r * 0.24, cy + r * 0.04, cx + r * 0.12, cy + r * 0.02)
      ..quadraticBezierTo(cx + r * 0.26, cy + r * 0.20, cx + r * 0.22, cy + r * 0.50)
      ..close();
    canvas.drawPath(dog, bodyPaint);

    // Coral collar band
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx + r * 0.02, cy + r * 0.02),
          width: r * 0.36,
          height: r * 0.10,
        ),
        Radius.circular(r * 0.05),
      ),
      Paint()..color = PawColors.coral,
    );

    // Tiny Cream eye
    canvas.drawCircle(
      Offset(cx + r * 0.09, cy - r * 0.20),
      r * 0.045,
      Paint()..color = PawColors.cream,
    );

    // Floating paw accent
    canvas.save();
    canvas.translate(cx + r * 0.52, cy - r * 0.62);
    canvas.rotate(0.28);
    const PawMarkPainter(color: PawColors.coral).paint(
      canvas,
      Size(r * 0.46, r * 0.46),
    );
    canvas.restore();

    // Sage sparkle dots
    canvas.drawCircle(
      Offset(cx - r * 0.66, cy - r * 0.36),
      r * 0.075,
      Paint()..color = PawColors.sage,
    );
    canvas.drawCircle(
      Offset(cx - r * 0.52, cy - r * 0.60),
      r * 0.045,
      Paint()..color = PawColors.coral,
    );
  }

  @override
  bool shouldRepaint(covariant _PetsArtPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Onboarding illustration 2: checklist card with Coral & Sage ticks.
class OnboardingChecklistArt extends StatelessWidget {
  const OnboardingChecklistArt({super.key, this.size = 200});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ChecklistArtPainter(isDark: isDark),
      ),
    );
  }
}

class _ChecklistArtPainter extends CustomPainter {
  const _ChecklistArtPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.04,
      Paint()..color = isDark ? PawColors.darkSurfaceHigh : PawColors.sageSoft,
    );

    // Card
    final cardRect = Rect.fromCenter(
      center: Offset(cx, cy + r * 0.04),
      width: r * 1.18,
      height: r * 1.24,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cardRect, Radius.circular(r * 0.16)),
      Paint()..color = isDark ? PawColors.darkSurface : PawColors.cream,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cardRect, Radius.circular(r * 0.16)),
      Paint()
        ..color = isDark ? PawColors.darkOutline : PawColors.navyOutline16
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Header pill
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cardRect.top),
          width: r * 0.56,
          height: r * 0.18,
        ),
        Radius.circular(r * 0.09),
      ),
      Paint()..color = PawColors.navy,
    );

    final rowColors = [PawColors.sage, PawColors.coral, PawColors.apricot];
    final rowWidths = [0.56, 0.44, 0.50];
    for (var i = 0; i < 3; i++) {
      final ry = cardRect.top + r * (0.34 + i * 0.30);
      final circleCenter = Offset(cardRect.left + r * 0.24, ry);
      canvas.drawCircle(circleCenter, r * 0.10, Paint()..color = rowColors[i]);

      if (i < 2) {
        final check = Path()
          ..moveTo(circleCenter.dx - r * 0.04, circleCenter.dy)
          ..lineTo(circleCenter.dx - r * 0.01, circleCenter.dy + r * 0.035)
          ..lineTo(circleCenter.dx + r * 0.045, circleCenter.dy - r * 0.035);
        canvas.drawPath(
          check,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            cardRect.left + r * 0.42,
            ry - r * 0.045,
            r * rowWidths[i],
            r * 0.09,
          ),
          Radius.circular(r * 0.05),
        ),
        Paint()
          ..color = (isDark ? PawColors.darkOutline : PawColors.sandDeep),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChecklistArtPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Onboarding illustration 3: weight trend line + health shield badge.
class OnboardingHealthArt extends StatelessWidget {
  const OnboardingHealthArt({super.key, this.size = 200});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HealthArtPainter(isDark: isDark),
      ),
    );
  }
}

class _HealthArtPainter extends CustomPainter {
  const _HealthArtPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.04,
      Paint()..color = isDark ? PawColors.darkSurfaceHigh : PawColors.coralSoft,
    );

    final cardRect = Rect.fromCenter(
      center: Offset(cx - r * 0.04, cy + r * 0.06),
      width: r * 1.30,
      height: r * 0.96,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cardRect, Radius.circular(r * 0.16)),
      Paint()..color = isDark ? PawColors.darkSurface : PawColors.cream,
    );

    // Trend grid lines
    final gridPaint = Paint()
      ..color = isDark ? PawColors.darkOutlineVariant : PawColors.sandDeep
      ..strokeWidth = 1.5;
    for (var i = 1; i <= 3; i++) {
      final y = cardRect.top + cardRect.height * (i / 4);
      canvas.drawLine(
        Offset(cardRect.left + 16, y),
        Offset(cardRect.right - 16, y),
        gridPaint,
      );
    }

    // Trend line
    final pts = [
      Offset(cardRect.left + cardRect.width * 0.12, cardRect.bottom - cardRect.height * 0.28),
      Offset(cardRect.left + cardRect.width * 0.34, cardRect.bottom - cardRect.height * 0.48),
      Offset(cardRect.left + cardRect.width * 0.56, cardRect.bottom - cardRect.height * 0.42),
      Offset(cardRect.left + cardRect.width * 0.84, cardRect.bottom - cardRect.height * 0.72),
    ];

    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      line.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = PawColors.coral
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final pt in pts) {
      canvas.drawCircle(pt, 5.5, Paint()..color = PawColors.navy);
      canvas.drawCircle(pt, 2.5, Paint()..color = PawColors.cream);
    }

    // Floating Sage health badge
    final badgeCenter = Offset(cardRect.right - r * 0.10, cardRect.top + r * 0.04);
    canvas.drawCircle(badgeCenter, r * 0.24, Paint()..color = PawColors.sage);
    final plusPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(badgeCenter.dx - r * 0.09, badgeCenter.dy),
      Offset(badgeCenter.dx + r * 0.09, badgeCenter.dy),
      plusPaint,
    );
    canvas.drawLine(
      Offset(badgeCenter.dx, badgeCenter.dy - r * 0.09),
      Offset(badgeCenter.dx, badgeCenter.dy + r * 0.09),
      plusPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _HealthArtPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Compact empty-state paw & ring artwork.
class EmptyPawArt extends StatelessWidget {
  const EmptyPawArt({super.key, this.size = 112});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _EmptyBackdropPainter(isDark: isDark),
          ),
          Transform.rotate(
            angle: -math.pi / 18,
            child: PawMark(
              size: size * 0.48,
              color: PawColors.coral,
              accentColor: PawColors.cream,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyBackdropPainter extends CustomPainter {
  const _EmptyBackdropPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      center,
      size.width * 0.46,
      Paint()..color = isDark ? PawColors.darkSurfaceHigh : PawColors.apricotSoft,
    );
    canvas.drawCircle(
      center,
      size.width * 0.36,
      Paint()
        ..color = isDark ? PawColors.darkOutline : PawColors.apricot.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _EmptyBackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
