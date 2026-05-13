import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/layout.dart';
import '../../../shared/widgets/ambient_background.dart';
import '../../../shared/widgets/app_snack.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../auth/application/auth_controller.dart';
import '../../orders/data/models/order.dart';
import '../../orders/data/order_repository.dart';
import '../../products/data/models/product.dart';
import '../../products/data/product_repository.dart';
import '../../support/presentation/manager_card.dart';
import '../../templates/application/templates_controller.dart';
import '../../templates/data/models/cart_template.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final userName = auth is Authenticated ? auth.user.name : 'Клиент';
    final ordersAsync = ref.watch(ordersListProvider);
    final productsAsync = ref.watch(productsListProvider(''));

    final orders = ordersAsync.maybeWhen(
      data: (list) => list,
      orElse: () => <OrderSummary>[],
    );
    final products = productsAsync.maybeWhen(
      data: (list) => list,
      orElse: () => <Product>[],
    );

    final showDashboardSkeleton =
        ordersAsync.isLoading && !ordersAsync.hasValue;
    final inventory = _InventoryStats.from(orders, products);
    final activeOrder = orders.firstWhereOrNull((o) => o.isActive);
    final recent = orders.take(3).toList();

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.gold,
            backgroundColor: AppColors.surfaceContainerHigh,
            onRefresh: () async {
              ref.invalidate(ordersListProvider);
              ref.invalidate(productsListProvider(''));
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                  20, 16, 20, AppLayout.bottomScrollPadding(context)),
              children: [
                _Header(userName: userName),
                const SizedBox(height: 22),
                _Greeting(userName: userName),
                const SizedBox(height: 24),
                if (showDashboardSkeleton) ...[
                  const HomeDashboardSkeleton(),
                  const SizedBox(height: 18),
                ] else ...[
                  _InventoryStatsGrid(stats: inventory)
                      .animate()
                      .fadeIn(duration: 360.ms)
                      .slideY(begin: 0.06, end: 0),
                  const SizedBox(height: 18),
                  if (activeOrder != null) ...[
                    _ActiveOrderCard(
                      order: activeOrder,
                      onTap: () => context.go('/orders/${activeOrder.id}'),
                    )
                        .animate()
                        .fadeIn(duration: 380.ms, delay: 80.ms)
                        .slideY(begin: 0.06, end: 0),
                    const SizedBox(height: 18),
                  ] else ...[
                    const SizedBox(height: 8),
                  ],
                ],
                const ManagerCard()
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 140.ms)
                    .slideY(begin: 0.06, end: 0),
                const SizedBox(height: 26),
                const _TemplatesSection(),
                _SectionHeader(
                  title: 'Последние заказы',
                  actionLabel: 'Все',
                  onAction: () => context.go('/orders'),
                ),
                const SizedBox(height: 12),
                if (recent.isEmpty && ordersAsync.hasValue)
                  const _EmptyBlock(
                    icon: Icons.inbox_outlined,
                    message: 'Здесь появятся ваши заказы.',
                  )
                else if (recent.isEmpty)
                  const _RecentOrdersSkeleton()
                else
                  ..._intersperse(
                    recent
                        .map((o) => _RecentOrderTile(
                              order: o,
                              onTap: () => context.go('/orders/${o.id}'),
                            ))
                        .toList(),
                    const SizedBox(height: 10),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _intersperse(List<Widget> children, Widget separator) {
    if (children.length <= 1) return children;
    final out = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      out.add(children[i]);
      if (i != children.length - 1) out.add(separator);
    }
    return out;
  }
}

extension<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}

class _InventoryStats {
  final int totalProducts;
  final int categories;
  final int monthOrders;
  final int delivered;
  final int lowStock;

  const _InventoryStats({
    required this.totalProducts,
    required this.categories,
    required this.monthOrders,
    required this.delivered,
    required this.lowStock,
  });

  factory _InventoryStats.from(
      List<OrderSummary> orders, List<Product> products) {
    final now = DateTime.now();
    final firstOfMonth = DateTime(now.year, now.month, 1);

    int monthOrders = 0;
    int delivered = 0;
    for (final o in orders) {
      if (!o.createdAt.isBefore(firstOfMonth)) monthOrders++;
      if (o.status == 'issued') delivered++;
    }

    final cats = <String>{};
    int lowStock = 0;
    for (final p in products) {
      if (p.category != null && p.category!.isNotEmpty) cats.add(p.category!);
      if (p.stock > 0 && p.stock <= 5) lowStock++;
    }

    return _InventoryStats(
      totalProducts: products.length,
      categories: cats.length,
      monthOrders: monthOrders,
      delivered: delivered,
      lowStock: lowStock,
    );
  }
}

class _Header extends ConsumerWidget {
  final String userName;
  const _Header({required this.userName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.goldGradient,
          ),
          alignment: Alignment.center,
          child: Text(
            userName.isEmpty ? '?' : userName.characters.first.toUpperCase(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.onGold,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'THE GILDED VAULT',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.goldDeep,
                      letterSpacing: 2.4,
                    ),
              ),
              Text('Личный кабинет',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        IconButton(
          onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          icon: const Icon(Icons.logout_rounded,
              color: AppColors.onSurfaceMuted),
          tooltip: 'Выйти',
        ),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  final String userName;
  const _Greeting({required this.userName});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 6
        ? 'Доброй ночи'
        : hour < 12
            ? 'Доброе утро'
            : hour < 18
                ? 'Добрый день'
                : 'Добрый вечер';

    final firstName = userName.split(' ').first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting,',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
        Text(firstName, style: Theme.of(context).textTheme.displayMedium),
      ],
    );
  }
}

class _InventoryStatsGrid extends StatelessWidget {
  final _InventoryStats stats;
  const _InventoryStatsGrid({required this.stats});

  @override
  Widget build(BuildContext context) {
    final monthFmt = DateFormat('LLLL', 'ru_RU');
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            children: [
              Text(
                'СКЛАД ${monthFmt.format(DateTime.now()).toUpperCase()}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.goldDeep,
                      letterSpacing: 2.2,
                    ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.inventory_2_rounded,
                label: 'Товаров',
                value: stats.totalProducts.toString(),
                hint: 'в каталоге',
                accent: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.category_rounded,
                label: 'Категорий',
                value: stats.categories.toString(),
                hint: 'разделов',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.receipt_long_rounded,
                label: 'Заказов',
                value: stats.monthOrders.toString(),
                hint: 'за месяц',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.verified_rounded,
                label: 'Доставлено',
                value: stats.delivered.toString(),
                hint: 'всего',
              ),
            ),
          ],
        ),
        if (stats.lowStock > 0) ...[
          const SizedBox(height: 12),
          TonalCard(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            color: AppColors.surfaceContainerHigh,
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: AppColors.gold.withValues(alpha: 0.12),
                  ),
                  child: const Icon(Icons.warning_amber_rounded,
                      color: AppColors.gold, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${stats.lowStock} ${_lowStockWord(stats.lowStock)} заканчиваются',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Стоит зарезервировать заранее',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _lowStockWord(int n) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return 'позиция';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'позиции';
    }
    return 'позиций';
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? hint;
  final bool accent;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.hint,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return TonalCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      color: AppColors.surfaceContainerHigh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: accent ? AppColors.goldGradient : null,
              color: accent
                  ? null
                  : AppColors.gold.withValues(alpha: 0.10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: accent ? AppColors.onGold : AppColors.gold,
            ),
          ),
          const SizedBox(height: 14),
          Text(label.toUpperCase(),
              style: text.labelMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
                letterSpacing: 1.5,
              )),
          const SizedBox(height: 6),
          Text(
            value,
            style: text.displayMedium?.copyWith(
              fontSize: 32,
              foreground: accent
                  ? (Paint()
                    ..shader = AppColors.goldGradient.createShader(
                        const Rect.fromLTWH(0, 0, 200, 40)))
                  : null,
              color: accent ? null : AppColors.onSurface,
            ),
          ),
          if (hint != null) ...[
            const SizedBox(height: 2),
            Text(hint!, style: text.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  final OrderSummary order;
  final VoidCallback onTap;
  const _ActiveOrderCard({required this.order, required this.onTap});

  static const _stages = <_Stage>[
    _Stage(key: 'new', label: 'Принят', icon: Icons.assignment_turned_in_rounded),
    _Stage(key: 'assembling', label: 'Собирается', icon: Icons.inventory_2_rounded),
    _Stage(key: 'ready', label: 'Готов', icon: Icons.local_shipping_rounded),
    _Stage(key: 'issued', label: 'Доставлен', icon: Icons.verified_rounded),
  ];

  int get _activeIndex {
    final i = _stages.indexWhere((s) => s.key == order.status);
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final activeIdx = _activeIndex;

    return TonalCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'ТЕКУЩИЙ ЗАКАЗ',
                style: text.labelMedium?.copyWith(
                  color: AppColors.goldDeep,
                  letterSpacing: 2.2,
                ),
              ),
              const Spacer(),
              Text(order.number, style: text.labelMedium),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_stages[activeIdx].label, style: text.headlineMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${order.itemsCount} позиций',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  order.statusLabel,
                  style: text.labelMedium?.copyWith(color: AppColors.gold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _StageRow(stages: _stages, activeIndex: activeIdx),
        ],
      ),
    );
  }
}

class _Stage {
  final String key;
  final String label;
  final IconData icon;
  const _Stage({required this.key, required this.label, required this.icon});
}

class _StageRow extends StatelessWidget {
  final List<_Stage> stages;
  final int activeIndex;
  const _StageRow({required this.stages, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < stages.length; i++) ...[
          _StageDot(
            stage: stages[i],
            done: i < activeIndex,
            active: i == activeIndex,
          ),
          if (i != stages.length - 1)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  gradient: i < activeIndex
                      ? AppColors.goldGradient
                      : LinearGradient(colors: [
                          AppColors.surfaceContainerHighest,
                          AppColors.surfaceContainerHighest,
                        ]),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _StageDot extends StatelessWidget {
  final _Stage stage;
  final bool done;
  final bool active;
  const _StageDot({
    required this.stage,
    required this.done,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final filled = done || active;
    final color = filled ? AppColors.gold : AppColors.onSurfaceMuted;

    return Column(
      mainAxisSize: MainAxisSize.min,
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
            color: filled ? AppColors.onGold : color,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 56,
          child: Text(
            stage.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: filled
                      ? AppColors.onSurface
                      : AppColors.onSurfaceMuted,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionHeader({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.gold,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _RecentOrderTile extends StatelessWidget {
  final OrderSummary order;
  final VoidCallback onTap;
  const _RecentOrderTile({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('d MMM, HH:mm', 'ru_RU');
    final text = Theme.of(context).textTheme;

    return TonalCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppColors.gold.withValues(alpha: 0.10),
            ),
            child: const Icon(Icons.receipt_long_outlined,
                color: AppColors.gold),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.number, style: text.titleLarge),
                const SizedBox(height: 4),
                Text(
                  '${order.itemsCount} позиций • ${dateFmt.format(order.createdAt)}',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              order.statusLabel,
              style: text.labelMedium?.copyWith(color: AppColors.gold),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentOrdersSkeleton extends StatelessWidget {
  const _RecentOrdersSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < 2; i++) ...[
          const OrderCardSkeleton(),
          if (i == 0) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _EmptyBlock extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyBlock({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return TonalCard(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      child: Center(
        child: Column(
          children: [
            Icon(icon, color: AppColors.onSurfaceMuted, size: 36),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplatesSection extends ConsumerWidget {
  const _TemplatesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(templatesControllerProvider);
    if (templates.isEmpty) return const SizedBox.shrink();

    final preview = templates.take(2).toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            title: 'Мой обычный заказ',
            actionLabel: 'Все',
            onAction: () => context.go('/home/templates'),
          ),
          const SizedBox(height: 12),
          ..._intersperse(
            preview.map((t) => _TemplateRow(template: t)).toList(),
            const SizedBox(height: 10),
          ),
        ],
      ),
    );
  }

  List<Widget> _intersperse(List<Widget> children, Widget separator) {
    if (children.length <= 1) return children;
    final out = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      out.add(children[i]);
      if (i != children.length - 1) out.add(separator);
    }
    return out;
  }
}

class _TemplateRow extends ConsumerStatefulWidget {
  final CartTemplate template;
  const _TemplateRow({required this.template});

  @override
  ConsumerState<_TemplateRow> createState() => _TemplateRowState();
}

class _TemplateRowState extends ConsumerState<_TemplateRow> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.template;
    final text = Theme.of(context).textTheme;

    return TonalCard(
      onTap: () => context.go('/home/templates'),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: AppColors.gold.withValues(alpha: 0.10),
            ),
            child: const Icon(Icons.bookmark_rounded,
                color: AppColors.gold, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.name, style: text.titleLarge),
                const SizedBox(height: 2),
                Text(
                  '${t.itemsCount} позиций',
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _MiniRepeatButton(busy: _busy, onTap: _apply),
        ],
      ),
    );
  }

  Future<void> _apply() async {
    setState(() => _busy = true);
    try {
      final apply = ref.read(applyTemplateProvider);
      final result = await apply(widget.template);
      if (!mounted) return;
      final msg = result.unavailable == 0
          ? 'Добавлено в корзину: ${result.added}'
          : 'Добавлено: ${result.added}, недоступно: ${result.unavailable}';
      showAppSnack(
        context,
        msg,
        kind: result.unavailable == 0
            ? AppSnackKind.success
            : AppSnackKind.info,
      );
      if (result.added > 0) context.go('/cart');
    } catch (e) {
      if (!mounted) return;
      showAppSnack(
        context,
        'Не удалось применить шаблон: $e',
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _MiniRepeatButton extends StatelessWidget {
  final bool busy;
  final VoidCallback onTap;
  const _MiniRepeatButton({required this.busy, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: AppColors.goldGradient,
          ),
          child: busy
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.refresh_rounded,
                        color: AppColors.onGold, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      'Повторить',
                      style:
                          Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: AppColors.onGold,
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
