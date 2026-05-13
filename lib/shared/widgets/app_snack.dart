import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme.dart';

enum AppSnackKind { info, success, error }

/// Top-anchored toast notification. Slides down from above the status bar,
/// hangs below it for [duration], then slides back up.
///
/// One toast at a time — calling again replaces the current one.
void showAppSnack(
  BuildContext context,
  String message, {
  AppSnackKind kind = AppSnackKind.info,
  Duration duration = const Duration(milliseconds: 2400),
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;

  _AppSnackController.instance.show(
    overlay: overlay,
    message: message,
    kind: kind,
    duration: duration,
  );
}

class _AppSnackController {
  _AppSnackController._();
  static final instance = _AppSnackController._();

  OverlayEntry? _entry;
  AnimationController? _animController;
  Timer? _dismissTimer;

  void show({
    required OverlayState overlay,
    required String message,
    required AppSnackKind kind,
    required Duration duration,
  }) {
    _disposeCurrent();

    final entry = OverlayEntry(
      builder: (ctx) => _AppSnackHost(
        message: message,
        kind: kind,
        onAnimationReady: (c) => _animController = c,
        onDismissRequested: dismiss,
      ),
    );

    _entry = entry;
    overlay.insert(entry);

    _dismissTimer = Timer(duration, dismiss);
  }

  Future<void> dismiss() async {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    final controller = _animController;
    final entry = _entry;
    if (controller == null || entry == null) return;
    try {
      await controller.reverse();
    } catch (_) {}
    if (entry.mounted) entry.remove();
    if (_entry == entry) {
      _entry = null;
      _animController = null;
    }
  }

  void _disposeCurrent() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _animController = null;
    final entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) entry.remove();
  }
}

class _AppSnackHost extends StatefulWidget {
  final String message;
  final AppSnackKind kind;
  final ValueChanged<AnimationController> onAnimationReady;
  final VoidCallback onDismissRequested;

  const _AppSnackHost({
    required this.message,
    required this.kind,
    required this.onAnimationReady,
    required this.onDismissRequested,
  });

  @override
  State<_AppSnackHost> createState() => _AppSnackHostState();
}

class _AppSnackHostState extends State<_AppSnackHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    widget.onAnimationReady(_ctrl);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = switch (widget.kind) {
      AppSnackKind.success => AppColors.emerald,
      AppSnackKind.error => AppColors.ruby,
      AppSnackKind.info => AppColors.gold,
    };
    final icon = switch (widget.kind) {
      AppSnackKind.success => Icons.check_circle_rounded,
      AppSnackKind.error => Icons.error_outline_rounded,
      AppSnackKind.info => Icons.auto_awesome_rounded,
    };

    final topSafe = MediaQuery.viewPaddingOf(context).top;

    return Positioned(
      top: topSafe + 8,
      left: 16,
      right: 16,
      child: SafeArea(
        bottom: false,
        child: SlideTransition(
          position: _slide,
          child: FadeTransition(
            opacity: _fade,
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                onTap: widget.onDismissRequested,
                onVerticalDragUpdate: (d) {
                  if (d.delta.dy < -2) widget.onDismissRequested();
                },
                child: _AppSnackBody(
                  message: widget.message,
                  accent: accent,
                  icon: icon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppSnackBody extends StatelessWidget {
  final String message;
  final Color accent;
  final IconData icon;
  const _AppSnackBody({
    required this.message,
    required this.accent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accent.withValues(alpha: 0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: accent.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: accent),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: accent.withValues(alpha: 0.14),
                  ),
                  child: Icon(icon, color: accent, size: 18),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 14, 16, 14),
                  child: Text(
                    message,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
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
