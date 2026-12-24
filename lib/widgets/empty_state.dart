import 'package:material_ui/material_ui.dart';

import 'animated_primitives.dart';
import 'paw_illustrations.dart';
import 'phosphor_shim.dart';

/// Empty state view with floating paw art and exactly one clear CTA.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon = PhosphorIconsBold.plus,
    this.compact = false,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final PhosphorIconData actionIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: 28,
          vertical: compact ? 16 : 24,
        ),
        child: FadeSlideEntrance(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GentleFloat(
                child: EmptyPawArt(size: compact ? 84 : 112),
              ),
              SizedBox(height: compact ? 14 : 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: compact
                    ? textTheme.titleLarge
                    : textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: onAction,
                  icon: PhosphorIcon(actionIcon, size: 18),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
