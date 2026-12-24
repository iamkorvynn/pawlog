import 'package:material_ui/material_ui.dart';

import '../domain/logic/date_utils.dart';
import '../domain/models/due_status.dart';
import '../theme/pawlog_colors.dart';

/// Contrast-safe due status pill using Clay (overdue), Coral Deep (due today),
/// and Sage Deep (upcoming).
class DueBadge extends StatelessWidget {
  const DueBadge({
    super.key,
    required this.status,
    this.daysDelta,
    this.compact = false,
  });

  final DueStatus status;
  final int? daysDelta;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (status == DueStatus.none) return const SizedBox.shrink();

    final (Color bg, Color fg) = switch (status) {
      DueStatus.overdue => (
          isDark ? PawColors.darkClaySoft : PawColors.claySoft,
          isDark ? PawColors.darkClay : PawColors.clay,
        ),
      DueStatus.dueToday => (
          isDark ? PawColors.darkApricotSoft : PawColors.coralSoft,
          isDark ? PawColors.darkCoralText : PawColors.coralDeep,
        ),
      DueStatus.upcoming => (
          isDark ? PawColors.darkSageSoft : PawColors.sageSoft,
          isDark ? PawColors.darkSage : PawColors.sageDeep,
        ),
      DueStatus.none => (Colors.transparent, Colors.transparent),
    };

    final label = daysDelta != null
        ? PawDateUtils.formatRelativeDue(daysDelta!)
        : status.label;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: 'PublicSans',
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
