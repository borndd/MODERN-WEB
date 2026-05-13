import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Tonal card — no borders. Rises above surface via colour tier.
class TonalCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? color;
  final VoidCallback? onTap;
  final bool showGhostBorder;

  const TonalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 22,
    this.color,
    this.onTap,
    this.showGhostBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final decoration = BoxDecoration(
      color: color ?? AppColors.surfaceContainerHigh,
      borderRadius: radius,
      border: showGhostBorder
          ? Border.all(color: AppColors.ghostBorder, width: 1)
          : null,
    );

    final content = Container(
      decoration: decoration,
      padding: padding,
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: AppColors.gold.withValues(alpha: 0.06),
        highlightColor: AppColors.gold.withValues(alpha: 0.04),
        child: content,
      ),
    );
  }
}

// Legacy alias so existing imports keep working.
typedef GlassCard = TonalCard;
