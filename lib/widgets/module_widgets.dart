import 'package:material_ui/material_ui.dart';

import '../theme/pawlog_colors.dart';
import '../theme/pawlog_theme.dart';
import 'animated_primitives.dart';
import 'empty_state.dart';
import 'phosphor_shim.dart';

/// Shared building blocks for the care-expansion module screens, keeping the
/// locked palette, Phosphor-only iconography, and animations-everywhere
/// rules consistent across every module.

/// Scaffold with a consistent app bar and animated add FAB for module screens.
class ModuleScaffold extends StatelessWidget {
  const ModuleScaffold({
    super.key,
    required this.title,
    required this.body,
    this.fabLabel,
    this.onFab,
    this.actions,
  });

  final String title;
  final Widget body;
  final String? fabLabel;
  final VoidCallback? onFab;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      floatingActionButton: (fabLabel != null && onFab != null)
          ? FloatingActionButton.extended(
              onPressed: onFab,
              icon: const PhosphorIcon(PhosphorIconsBold.plus, size: 20),
              label: Text(fabLabel!),
            )
          : null,
      body: body,
    );
  }
}

/// Card section with an eyebrow heading and staggered entrance.
class ModuleSection extends StatelessWidget {
  const ModuleSection({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.trailing,
    this.index = 0,
  });

  final String title;
  final Widget child;
  final PhosphorIconData? icon;
  final Widget? trailing;
  final int index;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FadeSlideEntrance(
      delay: Duration(milliseconds: 40 * index),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: PawTheme.cardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  PhosphorIcon(icon!, size: 20),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(title, style: textTheme.titleMedium),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// One row in a module list: icon disc, title, subtitle, optional trailing
/// pill and delete affordance. Semantics-labelled for screen readers.
class ModuleEntryTile extends StatelessWidget {
  const ModuleEntryTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.pillLabel,
    this.pillColor,
    this.onTap,
    this.onDelete,
    this.index = 0,
  });

  final PhosphorIconData icon;
  final String title;
  final String subtitle;
  final String? pillLabel;
  final Color? pillColor;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final int index;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tile = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: PawTheme.cardDecoration(context),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isDark ? PawColors.darkApricotSoft : PawColors.apricotSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(child: PhosphorIcon(icon, size: 22)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (pillLabel != null) ...[
            const SizedBox(width: 8),
            StatusPill(label: pillLabel!, color: pillColor),
          ],
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete $title',
              onPressed: onDelete,
              icon: const PhosphorIcon(PhosphorIconsRegular.trash, size: 20),
            ),
        ],
      ),
    );
    return FadeSlideEntrance(
      delay: Duration(milliseconds: 35 * (index > 10 ? 10 : index)),
      child: Semantics(
        button: onTap != null,
        label: '$title. $subtitle${pillLabel != null ? '. $pillLabel' : ''}',
        child: onTap == null ? tile : BouncyPress(onTap: onTap!, child: tile),
      ),
    );
  }
}

/// Small status pill. Always carries a text label (never colour-only).
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = color ??
        (isDark ? PawColors.darkSage : PawColors.sageDeep);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: fg.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: fg, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Animated linear progress with a text label (goal progress rows).
class ModuleProgress extends StatelessWidget {
  const ModuleProgress({
    super.key,
    required this.label,
    required this.ratio,
    required this.valueText,
  });

  final String label;
  final double ratio;
  final String valueText;

  @override
  Widget build(BuildContext context) {
    final clamped = ratio.clamp(0.0, 1.0).toDouble();
    return Semantics(
      label: '$label: $valueText, ${(clamped * 100).round()} percent',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label,
                    style: Theme.of(context).textTheme.bodyMedium),
              ),
              Text(valueText,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      )),
            ],
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: clamped),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 10,
                backgroundColor:
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                color: PawColors.sage,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty state for a module list with exactly one action.
class ModuleEmpty extends StatelessWidget {
  const ModuleEmpty({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: title,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      compact: true,
    );
  }
}

/// Confirmation dialog for destructive module actions.
Future<bool> confirmModuleDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Shows a snackbar with an optional undo action.
void showModuleSnack(
  BuildContext context,
  String message, {
  VoidCallback? onUndo,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      action: onUndo == null
          ? null
          : SnackBarAction(label: 'Undo', onPressed: onUndo),
    ),
  );
}

/// `12 Jan 2026` style date label used across module screens.
String moduleDateLabel(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

/// `12 Jan, 4:30 PM` style date-time label.
String moduleDateTimeLabel(DateTime date) {
  final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour >= 12 ? 'PM' : 'AM';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]}, $hour12:$minute $suffix';
}

/// Loading state shown while module data streams first emit.
class ModuleLoading extends StatelessWidget {
  const ModuleLoading({super.key, this.message = 'Loading your care data…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: message,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Error state with a retry action for module screens.
class ModuleError extends StatelessWidget {
  const ModuleError({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'Something went wrong',
      message: message,
      actionLabel: onRetry == null ? null : 'Try again',
      onAction: onRetry,
      compact: true,
    );
  }
}
