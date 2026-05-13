import 'package:flutter/widgets.dart';

/// Geometry of the persistent glass navbar in [HomeShell].
/// One source of truth — every screen below the shell pulls from here so
/// floating action docks and scroll views never collide with the navbar
/// across iPhone SE → iPhone 17 Pro Max → tablets.
///
/// Geometry is **device-aware**: navbar height and bottom margin scale
/// with screen size and safe-area depth so the bar feels balanced on
/// compact phones (60pt tall, sitting close to the edge) and tall Pro Max
/// devices (70pt tall, calibrated above the home indicator).
class AppLayout {
  AppLayout._();

  /// Side inset of the navbar pill (must match shell.dart Padding L/R).
  static const double navBarSideMargin = 16;

  /// Breathing room between any floating element and the top of the navbar.
  static const double dockClearance = 12;

  /// Default vertical inset for content inside an action dock.
  static const double dockInnerVertical = 14;

  /// Visual height of the navbar pill — adaptive per device.
  /// Compact phones get 60pt, large Pro Max-class devices get 70pt for
  /// proportional balance with the rest of the UI.
  static double navBarHeight(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    if (h < 700) return 60;   // iPhone SE
    if (h < 820) return 64;   // iPhone 13 mini and similar
    if (h < 900) return 68;   // iPhone 14 / 15 standard
    return 70;                 // iPhone 17 Pro Max class & tablets
  }

  /// Distance from the device bottom edge to the navbar pill's bottom edge.
  /// On devices with a home indicator we sit ~18pt above the edge — clear of
  /// the indicator's interaction zone but not floating high. On older
  /// devices without an indicator a fixed 12pt is used.
  static double navBarBottomMargin(BuildContext context) {
    final safe = MediaQuery.viewPaddingOf(context).bottom;
    if (safe >= 20) return 18;
    return 12;
  }

  /// Total reserved height occupied by navbar + bottom margin + clearance.
  /// Use this as the bottom padding for content that lives below an action dock.
  static double bottomNavReserved(BuildContext context) {
    return navBarBottomMargin(context) + navBarHeight(context) + dockClearance;
  }

  /// Scroll-view bottom padding when the screen has NO floating action dock —
  /// just the persistent navbar to clear.
  static double bottomScrollPadding(BuildContext context) {
    return bottomNavReserved(context) + 16;
  }

  /// Scroll-view bottom padding when the screen DOES have a floating action dock.
  /// Pass the dock's intrinsic height so content scrolls past it cleanly.
  static double bottomScrollPaddingWithDock(
    BuildContext context, {
    required double dockHeight,
  }) {
    return bottomNavReserved(context) + dockHeight + 16;
  }
}
