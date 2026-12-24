import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/logic/stats_calculator.dart';
import '../domain/models/app_preferences.dart';
import '../domain/models/pet_records.dart';
import '../theme/pawlog_colors.dart';

/// Animated 7-day care bar chart painted with CustomPainter.
class WeeklyCareBarChart extends StatelessWidget {
  const WeeklyCareBarChart({
    super.key,
    required this.series,
    this.height = 148,
  });

  final List<DailyCareCount> series;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    return SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: reduce ? 1.0 : 0.0, end: 1.0),
        duration: reduce ? Duration.zero : const Duration(milliseconds: 620),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return Column(
            children: [
              Expanded(
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _WeeklyBarsPainter(
                    series: series,
                    progress: progress,
                    isDark: isDark,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: series.asMap().entries.map((entry) {
                  final isToday = entry.key == series.length - 1;
                  return Text(
                    PawDateUtils.formatWeekdayInitial(entry.value.day),
                    style: labelStyle?.copyWith(
                      color: isToday
                          ? (isDark ? PawColors.apricot : PawColors.navy)
                          : null,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeeklyBarsPainter extends CustomPainter {
  const _WeeklyBarsPainter({
    required this.series,
    required this.progress,
    required this.isDark,
  });

  final List<DailyCareCount> series;
  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;

    var maxVal = 1;
    for (final s in series) {
      if (s.completed > maxVal) maxVal = s.completed;
    }

    // Subtle baseline
    canvas.drawLine(
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
      Paint()
        ..color = isDark ? PawColors.darkOutlineVariant : PawColors.navyOutline8
        ..strokeWidth = 1.2,
    );

    final slotWidth = size.width / series.length;
    final barWidth = math.min(24.0, slotWidth * 0.56);
    const topPadding = 18.0;
    final usableHeight = math.max(8.0, size.height - topPadding - 2);

    final countPainter = TextPainter(textDirection: TextDirection.ltr);

    for (var i = 0; i < series.length; i++) {
      final item = series[i];
      final isToday = i == series.length - 1;
      final centerX = slotWidth * i + slotWidth / 2;

      // Track pill
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth / 2,
          topPadding,
          barWidth,
          usableHeight,
        ),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        trackRect,
        Paint()
          ..color = isDark ? PawColors.darkSurfaceLow : PawColors.cream,
      );

      if (item.completed > 0) {
        final ratio = (item.completed / maxVal).clamp(0.0, 1.0);
        final barHeight = math.max(8.0, usableHeight * ratio * progress);
        final barTop = size.height - barHeight - 2;
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(centerX - barWidth / 2, barTop, barWidth, barHeight),
          const Radius.circular(8),
        );
        canvas.drawRRect(
          rect,
          Paint()
            ..color = isToday
                ? PawColors.coral
                : (isDark ? PawColors.apricot : PawColors.navy),
        );

        if (progress > 0.6) {
          countPainter.text = TextSpan(
            text: '${item.completed}',
            style: TextStyle(
              fontFamily: 'PublicSans',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: isDark ? PawColors.cream : PawColors.ink,
            ),
          );
          countPainter.layout();
          countPainter.paint(
            canvas,
            Offset(centerX - countPainter.width / 2, barTop - 15),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyBarsPainter oldDelegate) =>
      oldDelegate.series != series ||
      oldDelegate.progress != progress ||
      oldDelegate.isDark != isDark;
}

/// Animated weight trend line chart painted with CustomPainter.
class WeightTrendLineChart extends StatelessWidget {
  const WeightTrendLineChart({
    super.key,
    required this.entries,
    required this.unit,
    this.height = 172,
  });

  final List<WeightEntryRecord> entries;
  final WeightUnit unit;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final sorted = [...entries]
      ..sort((a, b) {
        final cmp = a.recordedAt.compareTo(b.recordedAt);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

    return SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: reduce ? 1.0 : 0.0, end: 1.0),
        duration: reduce ? Duration.zero : const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return CustomPaint(
            painter: _WeightTrendPainter(
              entries: sorted,
              unit: unit,
              progress: progress,
              isDark: isDark,
            ),
          );
        },
      ),
    );
  }
}

class _WeightTrendPainter extends CustomPainter {
  const _WeightTrendPainter({
    required this.entries,
    required this.unit,
    required this.progress,
    required this.isDark,
  });

  final List<WeightEntryRecord> entries;
  final WeightUnit unit;
  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.isEmpty) return;

    const leftPad = 44.0;
    const rightPad = 14.0;
    const topPad = 14.0;
    const bottomPad = 26.0;

    final chartRect = Rect.fromLTWH(
      leftPad,
      topPad,
      math.max(10.0, size.width - leftPad - rightPad),
      math.max(10.0, size.height - topPad - bottomPad),
    );

    final values = entries.map((e) => unit.fromKg(e.weightKg)).toList();
    var minV = values.reduce(math.min);
    var maxV = values.reduce(math.max);
    if ((maxV - minV).abs() < 0.01) {
      minV = math.max(0.0, minV - 1.0);
      maxV = maxV + 1.0;
    } else {
      final pad = (maxV - minV) * 0.16;
      minV = math.max(0.0, minV - pad);
      maxV = maxV + pad;
    }
    final range = maxV - minV;

    // Horizontal grid lines + y labels
    final gridPaint = Paint()
      ..color = isDark ? PawColors.darkOutlineVariant : PawColors.navyOutline8
      ..strokeWidth = 1;
    final labelStyle = TextStyle(
      fontFamily: 'PublicSans',
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: isDark ? PawColors.darkOnSurfaceMuted : PawColors.inkMuted,
    );
    final tp = TextPainter(textDirection: TextDirection.ltr);

    for (var i = 0; i <= 2; i++) {
      final frac = i / 2;
      final y = chartRect.bottom - frac * chartRect.height;
      canvas.drawLine(
        Offset(chartRect.left, y),
        Offset(chartRect.right, y),
        gridPaint,
      );
      final val = minV + frac * range;
      tp.text = TextSpan(text: val.toStringAsFixed(1), style: labelStyle);
      tp.layout();
      tp.paint(canvas, Offset(chartRect.left - tp.width - 8, y - tp.height / 2));
    }

    // Compute points
    final pts = <Offset>[];
    for (var i = 0; i < entries.length; i++) {
      final xFrac = entries.length == 1 ? 0.5 : i / (entries.length - 1);
      final yFrac = (values[i] - minV) / range;
      pts.add(
        Offset(
          chartRect.left + xFrac * chartRect.width,
          chartRect.bottom - yFrac * chartRect.height,
        ),
      );
    }

    // X-axis first and last date labels
    tp.text = TextSpan(
      text: PawDateUtils.formatMonthDay(entries.first.recordedAt),
      style: labelStyle,
    );
    tp.layout();
    tp.paint(canvas, Offset(chartRect.left, chartRect.bottom + 8));

    if (entries.length > 1) {
      tp.text = TextSpan(
        text: PawDateUtils.formatMonthDay(entries.last.recordedAt),
        style: labelStyle,
      );
      tp.layout();
      tp.paint(
        canvas,
        Offset(chartRect.right - tp.width, chartRect.bottom + 8),
      );
    }

    if (pts.length >= 2) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        final prev = pts[i - 1];
        final curr = pts[i];
        final midX = (prev.dx + curr.dx) / 2;
        path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
      }

      // Clip progressively along X for smooth draw-in animation
      canvas.save();
      canvas.clipRect(
        Rect.fromLTWH(
          chartRect.left - 8,
          0,
          (chartRect.width + 16) * progress,
          size.height,
        ),
      );

      final area = Path.from(path)
        ..lineTo(pts.last.dx, chartRect.bottom)
        ..lineTo(pts.first.dx, chartRect.bottom)
        ..close();

      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              PawColors.coral.withValues(alpha: isDark ? 0.35 : 0.24),
              PawColors.coral.withValues(alpha: 0.0),
            ],
          ).createShader(chartRect),
      );

      canvas.drawPath(
        path,
        Paint()
          ..color = PawColors.coral
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }

    // Data point dots
    for (var i = 0; i < pts.length; i++) {
      final threshold = pts.length == 1 ? 0.0 : i / (pts.length - 1);
      if (progress + 0.04 < threshold) continue;
      final isLatest = i == pts.length - 1;
      canvas.drawCircle(
        pts[i],
        isLatest ? 5.5 : 4.0,
        Paint()..color = isDark ? PawColors.apricot : PawColors.navy,
      );
      canvas.drawCircle(
        pts[i],
        isLatest ? 2.5 : 1.8,
        Paint()..color = isDark ? PawColors.darkSurface : PawColors.cream,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeightTrendPainter oldDelegate) =>
      oldDelegate.entries != entries ||
      oldDelegate.unit != unit ||
      oldDelegate.progress != progress ||
      oldDelegate.isDark != isDark;
}
