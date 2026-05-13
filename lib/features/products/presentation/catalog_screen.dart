import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/haptics.dart';
import '../../../core/layout.dart';
import '../../../shared/widgets/ambient_background.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/app_snack.dart';
import '../../../shared/widgets/skeleton.dart';
import '../../../shared/widgets/product_image.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../cart/application/cart_controller.dart';
import '../data/models/product.dart';
import '../data/product_repository.dart';

final catalogSearchProvider = StateProvider<String>((ref) => '');
final catalogCategoryProvider = StateProvider<String?>((ref) => null);

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      ref.read(catalogSearchProvider.notifier).state = value.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final search = ref.watch(catalogSearchProvider);
    final category = ref.watch(catalogCategoryProvider);
    final async = ref.watch(productsListProvider(search));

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
                  child: Row(
                    children: [
                      Text('Каталог',
                          style:
                              Theme.of(context).textTheme.displayMedium),
                      const Spacer(),
                      _IconBubble(
                        icon: Icons.tune_rounded,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _onSearchChanged,
                    decoration: const InputDecoration(
                      hintText: 'Поиск по названию или SKU',
                      prefixIcon: Icon(Icons.search,
                          color: AppColors.onSurfaceVariant),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _CategoryChips(
                  products: async.valueOrNull ?? const [],
                  selected: category,
                  onSelect: (c) =>
                      ref.read(catalogCategoryProvider.notifier).state = c,
                ),
              ),
              async.when(
                loading: () => SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                      20, 4, 20, AppLayout.bottomScrollPadding(context)),
                  sliver: SliverList.separated(
                    itemCount: 5,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (_, _) => const ProductCardSkeleton(),
                  ),
                ),
                error: (err, _) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Не удалось загрузить каталог\n$err',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ),
                data: (all) {
                  final items = category == null
                      ? all
                      : all
                          .where((p) => (p.category ?? '') == category)
                          .toList();
                  if (items.isEmpty) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text('Ничего не найдено')),
                    );
                  }
                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      20, 4, 20, AppLayout.bottomScrollPadding(context)),
                    sliver: SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 16),
                      itemBuilder: (_, i) => ProductCard(product: items[i])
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

class _IconBubble extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBubble({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(Icons.tune_rounded,
              color: AppColors.onSurfaceVariant, size: 20),
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final List<Product> products;
  final String? selected;
  final ValueChanged<String?> onSelect;

  const _CategoryChips({
    required this.products,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final categories = <String>{};
    for (final p in products) {
      if (p.category != null && p.category!.isNotEmpty) {
        categories.add(p.category!);
      }
    }
    final list = categories.toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            _Chip(
              label: 'Все',
              selected: selected == null,
              onTap: () => onSelect(null),
            ),
            for (final c in list)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _Chip(
                  label: c,
                  selected: selected == c,
                  onTap: () => onSelect(c),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.gold.withValues(alpha: 0.14)
          : AppColors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: selected
                ? Border.all(
                    color: AppColors.gold.withValues(alpha: 0.45),
                    width: 1,
                  )
                : null,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected
                      ? AppColors.gold
                      : AppColors.onSurfaceVariant,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ),
      ),
    );
  }
}

class ProductCard extends ConsumerWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockFmt = NumberFormat('#,##0.##', 'ru_RU');
    final text = Theme.of(context).textTheme;
    final status = StockBadge.fromStock(product.stock);
    final inCart = ref.watch(
      cartProvider.select((c) => c.lineFor(product.id) != null),
    );

    return TonalCard(
      onTap: () => context.push('/catalog/${product.id}', extra: product),
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductImage(
            name: product.name,
            imageUrl: product.imageUrl,
            size: 72,
            radius: 18,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleLarge,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(product.sku, style: text.bodySmall),
                    if (product.category != null) ...[
                      const SizedBox(width: 6),
                      Text('•',
                          style: text.bodySmall?.copyWith(
                              color: AppColors.onSurfaceMuted)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          product.category!,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    StockBadge(status: status),
                    const SizedBox(width: 8),
                    Text(
                      '${stockFmt.format(product.stock)} ${product.unitLabel}',
                      style: text.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: _AddIconButton(
                    active: inCart,
                    onTap: () {
                      Haptics.light();
                      ref.read(cartProvider.notifier).add(product);
                      showAppSnack(
                        context,
                        '${product.name} добавлен в корзину',
                        kind: AppSnackKind.success,
                        duration: const Duration(milliseconds: 1600),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddIconButton extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;
  const _AddIconButton({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 40,
          width: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Icon(
            active ? Icons.check_rounded : Icons.add_rounded,
            color: AppColors.onGold,
            size: 20,
          ),
        ),
      ),
    );
  }
}
