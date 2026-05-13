import 'package:flutter/material.dart';

import '../../app/theme.dart';

enum StockStatus { inStock, lowStock, outOfStock }

class StockBadge extends StatelessWidget {
  final StockStatus status;
  const StockBadge({super.key, required this.status});

  static StockStatus fromStock(double stock, {double low = 5}) {
    if (stock <= 0) return StockStatus.outOfStock;
    if (stock <= low) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      StockStatus.inStock => ('В наличии', AppColors.emerald),
      StockStatus.lowStock => ('Заканчивается', AppColors.amber),
      StockStatus.outOfStock => ('Нет в наличии', AppColors.ruby),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class OrderStatusBadge extends StatelessWidget {
  final String status;
  final String label;
  const OrderStatusBadge({
    super.key,
    required this.status,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'new' => AppColors.gold,
      'assembling' => AppColors.amber,
      'ready' => AppColors.emerald,
      'issued' => AppColors.onSurfaceVariant,
      'partial' => AppColors.ruby,
      _ => AppColors.onSurfaceVariant,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: color, letterSpacing: 0.6),
      ),
    );
  }
}
