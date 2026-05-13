import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme.dart';
import '../../../core/haptics.dart';
import '../../../core/layout.dart';
import '../../../shared/widgets/ambient_background.dart';
import '../../../shared/widgets/app_snack.dart';
import '../../../shared/widgets/bottom_action_dock.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/product_image.dart';
import '../../cart/application/cart_controller.dart';
import '../../products/data/models/product.dart';
import '../../products/data/product_repository.dart';
import '../data/models/order.dart';
import '../data/order_repository.dart';

class OrderDetailScreen extends ConsumerWidget {
  final int orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: async.when(
            loading: () => const Column(
              children: [
                _TopBar(title: 'Заказ'),
                Expanded(
                  child: Center(child: CircularProgressIndicator.adaptive()),
                ),
              ],
            ),
            error: (e, _) => Column(
              children: [
                const _TopBar(title: 'Заказ'),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text('Не удалось загрузить заказ: $e'),
                    ),
                  ),
                ),
              ],
            ),
            data: (order) => _OrderBody(order: order),
          ),
        ),
      ),
    );
  }
}

class _OrderBody extends StatelessWidget {
  final OrderDetail order;
  const _OrderBody({required this.order});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('d MMMM yyyy, HH:mm', 'ru_RU');
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        _TopBar(title: order.number),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              AppLayout.bottomScrollPaddingWithDock(context, dockHeight: 100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'СОЗДАН ${dateFmt.format(order.createdAt).toUpperCase()}',
                  style: text.labelMedium?.copyWith(
                    color: AppColors.goldDeep,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 14),
                Text(order.statusLabel, style: text.displayMedium),
                const SizedBox(height: 22),
                _Timeline(
                  status: order.status,
                  createdAt: order.createdAt,
                  issuedAt: order.issuedAt,
                ),
                const SizedBox(height: 26),
                Text('Позиции', style: text.titleLarge),
                const SizedBox(height: 12),
                for (final item in order.items) ...[
                  _ItemTile(item: item),
                  const SizedBox(height: 10),
                ],
                if (order.comment != null && order.comment!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text('Комментарий', style: text.titleLarge),
                  const SizedBox(height: 8),
                  TonalCard(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      order.comment!,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                TonalCard(
                  color: AppColors.surfaceContainerLowest,
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: AppColors.gold.withValues(alpha: 0.10),
                        ),
                        child: const Icon(Icons.inventory_2_rounded,
                            color: AppColors.gold, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Всего в заказе', style: text.labelMedium),
                          const SizedBox(height: 2),
                          Text('${order.items.length} позиций',
                              style: text.headlineMedium),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _ActionBar(order: order),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  const _TopBar({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Material(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => context.pop(),
              borderRadius: BorderRadius.circular(14),
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(Icons.arrow_back_rounded,
                    color: AppColors.onSurfaceVariant, size: 20),
              ),
            ),
          ),
          const Spacer(),
          Text(
            title,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.goldDeep,
                  letterSpacing: 2.4,
                ),
          ),
          const Spacer(),
          const SizedBox(width: 42),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final String status;
  final DateTime createdAt;
  final DateTime? issuedAt;
  const _Timeline({
    required this.status,
    required this.createdAt,
    this.issuedAt,
  });

  static const _stages = <_Stage>[
    _Stage(
      key: 'new',
      label: 'Принят',
      hint: 'Заказ зарегистрирован',
      icon: Icons.assignment_turned_in_rounded,
    ),
    _Stage(
      key: 'assembling',
      label: 'Собирается',
      hint: 'Кладовщик готовит позиции',
      icon: Icons.inventory_2_rounded,
    ),
    _Stage(
      key: 'ready',
      label: 'Готов к отправке',
      hint: 'Отправляется к вам',
      icon: Icons.local_shipping_rounded,
    ),
    _Stage(
      key: 'issued',
      label: 'Доставлен',
      hint: 'Заказ выдан',
      icon: Icons.verified_rounded,
    ),
  ];

  int get _activeIndex {
    final i = _stages.indexWhere((s) => s.key == status);
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('d MMM, HH:mm', 'ru_RU');
    final activeIdx = _activeIndex;

    return TonalCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < _stages.length; i++)
            _TimelineRow(
              stage: _stages[i],
              done: i < activeIdx,
              active: i == activeIdx,
              isLast: i == _stages.length - 1,
              timestamp: i == 0
                  ? dateFmt.format(createdAt)
                  : (i == _stages.length - 1 && issuedAt != null)
                      ? dateFmt.format(issuedAt!)
                      : null,
            ),
        ],
      ),
    );
  }
}

class _Stage {
  final String key;
  final String label;
  final String hint;
  final IconData icon;
  const _Stage({
    required this.key,
    required this.label,
    required this.hint,
    required this.icon,
  });
}

class _TimelineRow extends StatelessWidget {
  final _Stage stage;
  final bool done;
  final bool active;
  final bool isLast;
  final String? timestamp;

  const _TimelineRow({
    required this.stage,
    required this.done,
    required this.active,
    required this.isLast,
    this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    final filled = done || active;
    final text = Theme.of(context).textTheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: filled ? AppColors.goldGradient : null,
                  color: filled ? null : AppColors.surfaceContainerHighest,
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.35),
                            blurRadius: 14,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  stage.icon,
                  size: 16,
                  color: filled
                      ? AppColors.onGold
                      : AppColors.onSurfaceMuted,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: done
                        ? AppColors.gold.withValues(alpha: 0.55)
                        : AppColors.surfaceContainerHighest,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 14 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          stage.label,
                          style: text.titleLarge?.copyWith(
                            color: filled
                                ? AppColors.onSurface
                                : AppColors.onSurfaceMuted,
                          ),
                        ),
                      ),
                      if (timestamp != null)
                        Text(
                          timestamp!,
                          style: text.bodySmall?.copyWith(
                            color: AppColors.onSurfaceMuted,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stage.hint,
                    style: text.bodySmall?.copyWith(
                      color: filled
                          ? AppColors.onSurfaceVariant
                          : AppColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final OrderItemDetail item;
  const _ItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final qtyFmt = NumberFormat('#,##0.##', 'ru_RU');
    final text = Theme.of(context).textTheme;

    return TonalCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ProductImage(name: item.productName, size: 56, radius: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  item.unitLabel,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '×${qtyFmt.format(item.requestedQuantity)}',
            style: text.titleLarge?.copyWith(color: AppColors.gold),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends ConsumerStatefulWidget {
  final OrderDetail order;
  const _ActionBar({required this.order});

  @override
  ConsumerState<_ActionBar> createState() => _ActionBarState();
}

class _ActionBarState extends ConsumerState<_ActionBar> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    final text = Theme.of(context).textTheme;

    return BottomActionDock(
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: AppColors.surfaceContainerHighest,
              borderRadius: radius,
              child: InkWell(
                onTap: _share,
                borderRadius: radius,
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.ios_share_rounded,
                          color: AppColors.gold, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Чек',
                        style: text.titleMedium?.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Material(
              color: Colors.transparent,
              borderRadius: radius,
              child: InkWell(
                onTap: _busy ? null : _reorder,
                borderRadius: radius,
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: AppColors.goldGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child:
                                CircularProgressIndicator.adaptive(strokeWidth: 2),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.refresh_rounded,
                                  color: AppColors.onGold, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Повторить заказ',
                                style: text.titleMedium?.copyWith(
                                  color: AppColors.onGold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _share() async {
    final dateFmt = DateFormat('d MMM yyyy, HH:mm', 'ru_RU');
    final qtyFmt = NumberFormat('#,##0.##', 'ru_RU');
    final o = widget.order;

    final lines = <String>[
      'Заказ ${o.number}',
      'Создан: ${dateFmt.format(o.createdAt)}',
      'Статус: ${o.statusLabel}',
      '',
      ...o.items.map((i) =>
          '— ${i.productName}: ${qtyFmt.format(i.requestedQuantity)} ${i.unitLabel}'),
      '',
      'Всего позиций: ${o.items.length}',
    ];

    Haptics.light();
    await Share.share(
      lines.join('\n'),
      subject: 'Заказ ${o.number}',
    );
  }

  Future<void> _reorder() async {
    setState(() => _busy = true);
    Haptics.medium();
    try {
      final products =
          await ref.read(productsListProvider('').future);
      final byId = <int, Product>{for (final p in products) p.id: p};
      final cart = ref.read(cartProvider.notifier);
      int added = 0;
      int unavailable = 0;
      for (final item in widget.order.items) {
        final product = byId[item.productId];
        if (product == null) {
          unavailable++;
          continue;
        }
        cart.add(product, quantity: item.requestedQuantity);
        added++;
      }
      if (!mounted) return;
      final msg = unavailable == 0
          ? 'Добавлено в корзину: $added'
          : 'Добавлено: $added, недоступно: $unavailable';
      showAppSnack(
        context,
        msg,
        kind: unavailable == 0
            ? AppSnackKind.success
            : AppSnackKind.info,
      );
      if (added > 0) context.go('/cart');
    } catch (e) {
      if (!mounted) return;
      Haptics.heavy();
      showAppSnack(
        context,
        'Не удалось повторить: $e',
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
