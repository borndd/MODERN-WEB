import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/layout.dart';

/// Floating action area that lives above the persistent glass navbar.
///
/// Visual treatment is a soft vertical gradient — the action area "grows"
/// out of the content scrolling beneath it instead of sitting in a hard card.
/// Combined with the navbar below, the screen reads as one cohesive bottom
/// surface across iPhone SE → iPhone 17 Pro Max.
///
/// Use as a Scaffold's `bottomSheet` or place at the end of a Column.
class BottomActionDock extends StatelessWidget {
  final Widget child;

  /// Optional secondary row above the primary action (totals, hints, etc.).
  final Widget? header;

  const BottomActionDock({
    super.key,
    required this.child,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    final reserved = AppLayout.bottomNavReserved(context);
    final surface = AppColors.surface;

    return IgnorePointer(
      ignoring: false,
      child: Container(
        // Gradient fade so content scrolling beneath dissolves into the
        // action area rather than getting clipped at a hard edge.
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              surface.withValues(alpha: 0.0),
              surface.withValues(alpha: 0.85),
              surface,
            ],
            stops: const [0.0, 0.55, 1.0],
          ),
        ),
        padding: EdgeInsets.fromLTRB(20, 28, 20, reserved),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (header != null) ...[
              header!,
              const SizedBox(height: 14),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
