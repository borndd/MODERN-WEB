import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/haptics.dart';
import '../core/layout.dart';
import '../features/cart/application/cart_controller.dart';
import 'theme.dart';

class HomeShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const HomeShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartProvider).count;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: _GlassNavBar(
        currentIndex: navigationShell.currentIndex,
        cartCount: cartCount,
        onTap: (index) {
          if (index != navigationShell.currentIndex) Haptics.select();
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}

class _GlassNavBar extends StatelessWidget {
  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;

  const _GlassNavBar({
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
  });

  static const _items = [
    (_NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Главная')),
    (_NavItem(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'Каталог')),
    (_NavItem(icon: Icons.shopping_bag_outlined, activeIcon: Icons.shopping_bag_rounded, label: 'Корзина')),
    (_NavItem(icon: Icons.receipt_long_outlined, activeIcon: Icons.receipt_long_rounded, label: 'Заказы')),
    (_NavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications_rounded, label: 'Уведомления')),
  ];

  @override
  Widget build(BuildContext context) {
    // Geometry is calculated explicitly from AppLayout (no SafeArea wrap):
    // bottomMargin already incorporates the right clearance above the home
    // indicator on modern iPhones, and a comfortable margin on older devices.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppLayout.navBarSideMargin,
        0,
        AppLayout.navBarSideMargin,
        AppLayout.navBarBottomMargin(context),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: AppLayout.navBarHeight(context),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.ghostBorder, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (int i = 0; i < _items.length; i++)
                  _NavTile(
                    item: _items[i],
                    active: currentIndex == i,
                    badge: i == 2 && cartCount > 0 ? cartCount : null,
                    onTap: () => onTap(i),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

class _NavTile extends StatelessWidget {
  final _NavItem item;
  final bool active;
  final int? badge;
  final VoidCallback onTap;

  const _NavTile({
    required this.item,
    required this.active,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.gold : AppColors.onSurfaceMuted;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(active ? item.activeIcon : item.icon, color: color, size: 24),
                    if (badge != null)
                      Positioned(
                        right: -8,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            gradient: AppColors.goldGradient,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          constraints: const BoxConstraints(
                              minWidth: 16, minHeight: 16),
                          alignment: Alignment.center,
                          child: Text(
                            '$badge',
                            style: const TextStyle(
                              color: AppColors.onGold,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (active) ...[
                  const SizedBox(height: 3),
                  Container(
                    height: 3,
                    width: 14,
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
