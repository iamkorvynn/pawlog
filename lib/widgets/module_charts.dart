import 'package:material_ui/material_ui.dart';

import '../theme/pawlog_colors.dart';

/// Animated labelled bar chart for module stats (weekday completion,
/// monthly costs, symptom frequency). Bars tween on data change and the
/// whole chart carries a screen-reader summary.
class ModuleBarChart extends StatelessWidget {
  const ModuleBarChart({
    super.key,
    required this.bars,
    this.height = 120,
    this.color,
  });

  /// (label, value) pairs; values are scaled against the maximum.
  final List<(String, double)> bars;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (bars.isEmpty) {
      return const Text('No data yet.');
    }
    final maxValue = bars.map((bar) => bar.$2).reduce((a, b) => a > b ? a : b);
    final barColor = color ?? PawColors.sage;
    final summary = bars
        .map((bar) => '${bar.$1}: ${bar.$2.toStringAsFixed(0)}')
        .join(', ');
    return Semantics(
      label: 'Bar chart. $summary',
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final bar in bars)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          bar.$2 == 0
                              ? ''
                              : bar.$2.toStringAsFixed(
                                  bar.$2 % 1 == 0 ? 0 : 1,
                                ),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(
                            end: maxValue == 0 ? 0 : bar.$2 / maxValue,
                          ),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          builder: (context, ratio, _) => Container(
                            height: (height - 44) * ratio.clamp(0.02, 1.0),
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bar.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
