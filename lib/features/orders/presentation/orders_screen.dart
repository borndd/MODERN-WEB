import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/layout.dart';
import '../../../shared/widgets/ambient_background.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../../shared/widgets/status_badge.dart';
import '../data/models/order.dart';
import '../data/order_repository.dart';

final ordersStatusFilterProvider = StateProvider<String?>((ref) => null);

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ordersListProvider);
    final filter = ref.watch(ordersStatusFilterProvider);

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Мои заказы',
                          style: Theme.of(context).textTheme.displayMedium),
                      const SizedBox(height: 6),
                      Text('История и текущие заказы',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _StatusFilterRow(selected: filter),
              ),
              async.when(
                loading: () => SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                      20, 8, 20, AppLayout.bottomScrollPadding(context)),
                  sliver: SliverList.separated(
                    itemCount: 4,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, _) => const OrderCardSkeleton(),
                  ),
                ),
                error: (err, _) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text('Не удалось загрузить: $err'),
                  ),
                ),
                data: (all) {
                  final items = filter == null
                      ? all
                      : all.where((o) => o.status == filter).toList();
                  if (items.isEmpty) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text('Заказов пока нет')),
                    );
                  }
                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                        20, 8, 20, AppLayout.bottomScrollPadding(context)),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 12),
                      itemBuilder: (_, i) => _OrderCard(order: items[i])
                          .animate()
                          .fadeIn(
                              delay: Duration(milliseconds: 30 * i),
                              duration: 260.ms)
                          .slideY(begin: 0.06, end: 0),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusFilterRow extends ConsumerWidget {
  final String? selected;
  const _StatusFilterRow({required this.selected});

  static const _statuses = [
    (null, 'Все'),
    ('new', 'Новые'),
    ('assembling', 'Собираются'),
    ('ready', 'Готовы'),
    ('issued', 'Выданы'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (value, label) = _statuses[i];
          final active = selected == value;
          return Material(
            color: active
                ? AppColors.gold.withValues(alpha: 0.14)
                : AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              onTap: () => ref
                  .read(ordersStatusFilterProvider.notifier)
                  .state = value,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: active
                      ? Border.all(
                          color: AppColors.gold.withValues(alpha: 0.45),
                          width: 1)
                      : null,
                ),
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: active
                            ? AppColors.gold
                            : AppColors.onSurfaceVariant,
                        fontWeight:
                            active ? FontWeight.w700 : FontWeight.w500,
                      ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderSummary order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final dateFmt = DateFormat('d MMM yyyy · HH:mm', 'ru_RU');

    return TonalCard(
      onTap: () => context.go('/orders/${order.id}'),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(order.number, style: text.titleLarge),
              const Spacer(),
              OrderStatusBadge(
                status: order.status,
                label: order.statusLabel,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(dateFmt.format(order.createdAt),
              style: text.bodySmall),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined,
                  size: 16, color: AppColors.onSurfaceMuted),
              const SizedBox(width: 6),
              Text('${order.itemsCount} позиций',
                  style: text.bodyMedium),
            ],
          ),
        ],
      ),
    );
  }
}
