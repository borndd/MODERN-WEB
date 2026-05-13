import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/haptics.dart';
import '../../../core/layout.dart';
import '../../../shared/widgets/ambient_background.dart';
import '../../../shared/widgets/app_snack.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/neon_button.dart';
import '../../../shared/widgets/product_image.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../cart/application/cart_controller.dart';
import '../data/models/product.dart';
import '../data/product_recommendations.dart';
import '../data/product_repository.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  double _qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final text = Theme.of(context).textTheme;
    final stockFmt = NumberFormat('#,##0.##', 'ru_RU');
    final status = StockBadge.fromStock(p.stock);
    final allProducts =
        ref.watch(allProductsProvider).valueOrNull ?? const <Product>[];
    final recommendation = buildRecommendation(p, allProducts);

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _TopBar(onBack: () => context.pop()),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                      20, 8, 20, AppLayout.bottomScrollPadding(context)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hero(
                        tag: 'product-${p.id}',
                        child: Container(
                          width: double.infinity,
                          height: 280,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.gold.withValues(alpha: 0.25),
                                AppColors.goldDeep.withValues(alpha: 0.10),
                                AppColors.surfaceContainerHigh,
                              ],
                            ),
                          ),
                          alignment: Alignment.center,
                          child: ProductImage(
                            name: p.name,
                            imageUrl: p.imageUrl,
                            size: 160,
                            radius: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(p.name, style: text.displayMedium),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (p.category != null)
                            Text(p.category!,
                                style: text.titleMedium?.copyWith(
                                    color: AppColors.onSurfaceVariant)),
                          if (p.isImported) ...[
                            const SizedBox(width: 10),
                            Text('· Импорт',
                                style: text.bodySmall),
                          ],
                          const Spacer(),
                          StockBadge(status: status),
                        ],
                      ),
                      const SizedBox(height: 22),
                      TonalCard(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Доступно',
                                    style: text.labelMedium),
                                const SizedBox(height: 6),
                                Text(
                                  '${stockFmt.format(p.stock)} ${p.unitLabel}',
                                  style: text.headlineMedium,
                                ),
                              ],
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: AppColors.outlineVariant
                                  .withValues(alpha: 0.35),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Артикул',
                                    style: text.labelMedium),
                                const SizedBox(height: 6),
                                Text(p.sku, style: text.titleLarge),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (p.description != null &&
                          p.description!.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        Text('Описание', style: text.titleLarge),
                        const SizedBox(height: 10),
                        Text(
                          p.description!,
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                      ],
                      const SizedBox(height: 26),
                      Text('Количество', style: text.titleLarge),
                      const SizedBox(height: 10),
                      _QuantityRow(
                        quantity: _qty,
                        unit: p.unitLabel,
                        onMinus: () => setState(() {
                          _qty = (_qty - 1).clamp(1, 9999).toDouble();
                        }),
                        onPlus: () => setState(() {
                          _qty = (_qty + 1).clamp(1, p.stock).toDouble();
                        }),
                      ),
                      if (!recommendation.isEmpty) ...[
                        const SizedBox(height: 28),
                        _RecommendationSection(rec: recommendation),
                      ],
                      const SizedBox(height: 28),
                      GoldButton(
                        label: 'В корзину',
                        icon: Icons.shopping_bag_rounded,
                        onPressed: status == StockStatus.outOfStock
                            ? null
                            : () {
                                Haptics.medium();
                                ref.read(cartProvider.notifier).add(p, quantity: _qty);
                                showAppSnack(
                                  context,
                                  '${p.name} добавлен в корзину',
                                  kind: AppSnackKind.success,
                                  duration: const Duration(milliseconds: 1600),
                                );
                                context.pop();
                              },
                      ),
                    ],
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

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;
  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          _RoundIcon(icon: Icons.arrow_back_rounded, onTap: onBack),
          const Spacer(),
          Text('Товар',
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: AppColors.goldDeep, letterSpacing: 2.4)),
          const Spacer(),
          _RoundIcon(icon: Icons.bookmark_border_rounded, onTap: () {}),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundIcon({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: AppColors.onSurfaceVariant, size: 20),
        ),
      ),
    );
  }
}

class _QuantityRow extends StatelessWidget {
  final double quantity;
  final String unit;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  const _QuantityRow({
    required this.quantity,
    required this.unit,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fmt = NumberFormat('#,##0.##', 'ru_RU');
    return Row(
      children: [
        _QtyBtn(icon: Icons.remove_rounded, onTap: onMinus),
        Expanded(
          child: Center(
            child: Column(
              children: [
                Text(fmt.format(quantity), style: text.displayMedium),
                Text(unit,
                    style: text.bodySmall?.copyWith(
                      color: AppColors.onSurfaceMuted,
                    )),
              ],
            ),
          ),
        ),
        _QtyBtn(icon: Icons.add_rounded, onTap: onPlus),
      ],
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 54,
          height: 54,
          child: Icon(icon, color: AppColors.gold, size: 22),
        ),
      ),
    );
  }
}

class _RecommendationSection extends StatelessWidget {
  final ProductRecommendation rec;
  const _RecommendationSection({required this.rec});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome_rounded,
                color: AppColors.gold, size: 18),
            const SizedBox(width: 8),
            Text('Рекомендации шефа', style: text.titleLarge),
          ],
        ),
        if (rec.servingTips != null && rec.servingTips!.isNotEmpty) ...[
          const SizedBox(height: 12),
          TonalCard(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            color: AppColors.surfaceContainerHigh,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'КАК ПОДАТЬ И ХРАНИТЬ',
                  style: text.labelMedium?.copyWith(
                    color: AppColors.goldDeep,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  rec.servingTips!,
                  style: text.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (rec.pairings.isNotEmpty) ...[
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              'ХОРОШО СОЧЕТАЕТСЯ',
              style: text.labelMedium?.copyWith(
                color: AppColors.goldDeep,
                letterSpacing: 1.8,
              ),
            ),
          ),
          SizedBox(
            height: 220,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: rec.pairings.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _PairingTile(product: rec.pairings[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _PairingTile extends StatelessWidget {
  final Product product;
  const _PairingTile({required this.product});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 152,
      child: TonalCard(
        onTap: () => context.push('/catalog/${product.id}', extra: product),
        padding: EdgeInsets.zero,
        color: AppColors.surfaceContainerHigh,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductImage(
              name: product.name,
              imageUrl: product.imageUrl,
              size: 152,
              radius: 16,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(
                      fontSize: 13,
                      height: 1.25,
                    ),
                  ),
                  if (product.category != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      product.category!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: AppColors.gold),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
