import 'package:material_ui/material_ui.dart';

import '../theme/pawlog_theme.dart';
import 'animated_primitives.dart';
import 'phosphor_shim.dart';

/// Untitled UI-inspired stat tile with eyebrow label, icon badge, and animated counter.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.valueText,
    required this.icon,
    required this.accentBg,
    required this.accentFg,
    this.valueColor,
    this.onTap,
  });

  final String label;
  final int? value;
  final String? valueText;
  final PhosphorIconData icon;
  final Color accentBg;
  final Color accentFg;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tile = Container(
      padding: const EdgeInsets.all(14),
      decoration: PawTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Center(
                  child: PhosphorIcon(icon, size: 19, color: accentFg),
                ),
              ),
              const Spacer(),
              Expanded(
                flex: 3,
                child: Text(
                  label.toUpperCase(),
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (value != null)
            AnimatedCounter(
              value: value!,
              style: textTheme.displayMedium?.copyWith(
                fontSize: 30,
                height: 1.1,
                color: valueColor,
              ),
            )
          else
            Text(
              valueText ?? '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.headlineMedium?.copyWith(
                fontSize: 22,
                height: 1.2,
                color: valueColor,
              ),
            ),
        ],
      ),
    );

    final labelled = Semantics(
      button: onTap != null,
      label: '$label: ${value ?? valueText ?? 'not available'}',
      child: ExcludeSemantics(child: tile),
    );
    if (onTap == null) return labelled;
    return BouncyPress(onTap: onTap, child: labelled);
  }
}
