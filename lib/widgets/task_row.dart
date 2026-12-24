import 'package:material_ui/material_ui.dart';

import '../domain/models/due_status.dart';
import '../domain/models/pet_records.dart';
import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import 'animated_primitives.dart';
import 'due_badge.dart';
import 'paw_icons.dart';
import 'phosphor_shim.dart';

/// Actionable care task row used in Home dashboard and Today checklist.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.onComplete,
    this.onActions,
    this.onTapPet,
    this.isCompleting = false,
  });

  final ScheduledTask task;
  final VoidCallback onComplete;
  final VoidCallback? onActions;
  final VoidCallback? onTapPet;
  final bool isCompleting;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final accentFg = PawIcons.careForeground(
      task.schedule.careType,
      isDark: isDark,
    );
    final checkColor = task.status == DueStatus.overdue
        ? PawColors.clay
        : PawColors.sage;

    return BouncyPress(
      onTap: onTapPet,
      onLongPress: onActions,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: PawTheme.cardDecoration(
          context,
          borderColor: task.status == DueStatus.overdue
              ? (isDark ? PawColors.darkClay : PawColors.clay).withValues(alpha: 0.35)
              : null,
        ),
        child: Row(
          children: [
            AnimatedCheckCircle(
              checked: isCompleting,
              onTap: onComplete,
              accentColor: checkColor,
              semanticLabel:
                  'Mark ${task.schedule.displayTitle} complete for ${task.pet.name}',
            ),
            const SizedBox(width: 8),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isDark
                    ? PawColors.darkSurfaceHigh
                    : PawColors.cream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: PhosphorIcon(
                  PawIcons.careType(task.schedule.careType, duotone: true),
                  size: 20,
                  color: accentFg,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.schedule.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          task.pet.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(color: muted),
                        ),
                      ),
                      if (task.isSnoozed) ...[
                        const SizedBox(width: 6),
                        Text(
                          '· Snoozed',
                          style: textTheme.bodySmall?.copyWith(
                            color: muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            DueBadge(
              status: task.status,
              daysDelta: task.daysDelta,
              compact: true,
            ),
            if (onActions != null) ...[
              const SizedBox(width: 2),
              IconButton(
                tooltip: 'Snooze or skip',
                onPressed: onActions,
                icon: PhosphorIcon(
                  PhosphorIconsRegular.dotsThreeVertical,
                  size: 20,
                  color: muted,
                ),
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
