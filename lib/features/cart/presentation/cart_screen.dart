import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/haptics.dart';
import '../../../core/layout.dart';
import '../../../shared/widgets/ambient_background.dart';
import '../../../shared/widgets/app_snack.dart';
import '../../../shared/widgets/bottom_action_dock.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/neon_button.dart';
import '../../../shared/widgets/product_image.dart';
import '../../../core/push/push_service.dart';
import '../../orders/data/order_repository.dart';
import '../../templates/application/templates_controller.dart';
import '../../templates/presentation/save_template_dialog.dart';
import '../application/cart_controller.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _commentCtrl = TextEditingController();
  bool _placing = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveAsTemplate() async {
    final cart = ref.read(cartProvider);
    if (cart.lines.isEmpty) return;
    final name = await showSaveTemplateDialog(context);
    if (name == null) return;
    Haptics.light();
    final template = await ref
        .read(templatesControllerProvider.notifier)
        .saveFromCart(name: name, lines: cart.lines);
    if (!mounted) return;
    showAppSnack(
      context,
      'Шаблон «${template.name}» сохранён',
      kind: AppSnackKind.success,
    );
  }

  Future<void> _placeOrder() async {
    final cart = ref.read(cartProvider);
    if (cart.lines.isEmpty) return;
    Haptics.medium();
    setState(() => _placing = true);
    try {
      final orderId = await ref.read(orderRepositoryProvider).place(
            lines: cart.lines,
            comment: _commentCtrl.text.trim().isEmpty
                ? null
                : _commentCtrl.text.trim(),
          );
      ref.read(cartProvider.notifier).clear();
      ref.invalidate(ordersListProvider);
      await ref.read(pushServiceProvider).showOrderEvent(
            orderId: orderId,
            title: 'Заказ принят',
            body:
                'Мы уже передали его на сборку. Сообщим, когда отправим в путь.',
          );
      if (!mounted) return;
      _commentCtrl.clear();
      showAppSnack(
        context,
        'Заказ оформлен',
        kind: AppSnackKind.success,
      );
      context.go('/orders/$orderId');
    } catch (e) {
      if (!mounted) return;
      Haptics.heavy();
      showAppSnack(
        context,
        'Не удалось оформить заказ: $e',
        kind: AppSnackKind.error,
      );
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Корзина', style: text.displayMedium),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${cart.count} позиций',
                          style: text.bodyMedium?.copyWith(
                              color: AppColors.onSurfaceVariant)),
                    ),
                    const Spacer(),
                    if (cart.lines.isNotEmpty)
                      _SaveTemplateAction(onTap: _saveAsTemplate),
                  ],
                ),
              ),
              Expanded(
                child: cart.lines.isEmpty
                    ? _EmptyCart()
                    : ListView(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          12,
                          20,
                          AppLayout.bottomScrollPaddingWithDock(
                            context,
                            dockHeight: 168,
                          ),
                        ),
                        children: [
                          for (final line in cart.lines) ...[
                            _CartTile(line: line),
                            const SizedBox(height: 12),
                          ],
                          const SizedBox(height: 8),
                          TextField(
                            controller: _commentCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText:
                                  'Комментарий для кладовщика (необязательно)',
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomSheet: cart.lines.isEmpty
          ? null
          : _CheckoutBar(
              count: cart.count,
              loading: _placing,
              onPlace: _placing ? null : _placeOrder,
            ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: 0.10),
              ),
              child: const Icon(Icons.shopping_bag_outlined,
                  color: AppColors.gold, size: 42),
            ),
            const SizedBox(height: 18),
            Text('Корзина пуста', style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Перейди в каталог и добавь первые позиции — здесь они соберутся в заказ.',
              textAlign: TextAlign.center,
              style: text.bodyMedium
                  ?.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartTile extends ConsumerWidget {
  final CartLine line;
  const _CartTile({required this.line});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final qtyFmt = NumberFormat('#,##0.##', 'ru_RU');

    return TonalCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          ProductImage(
            name: line.product.name,
            imageUrl: line.product.imageUrl,
            size: 64,
            radius: 16,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleLarge),
                const SizedBox(height: 4),
                Text(
                  line.product.unitLabel,
                  style: text.bodySmall,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _StepBtn(
                      icon: Icons.remove_rounded,
                      onTap: () {
                        Haptics.select();
                        ref
                            .read(cartProvider.notifier)
                            .decrement(line.product.id);
                      },
                    ),
                    const SizedBox(width: 10),
                    Text(qtyFmt.format(line.quantity), style: text.titleLarge),
                    const SizedBox(width: 10),
                    _StepBtn(
                      icon: Icons.add_rounded,
                      onTap: () {
                        Haptics.select();
                        ref
                            .read(cartProvider.notifier)
                            .increment(line.product.id);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Haptics.light();
              ref.read(cartProvider.notifier).remove(line.product.id);
            },
            icon: const Icon(Icons.delete_outline_rounded,
                color: AppColors.onSurfaceMuted, size: 20),
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, color: AppColors.gold, size: 18),
        ),
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  final int count;
  final bool loading;
  final VoidCallback? onPlace;

  const _CheckoutBar({
    required this.count,
    required this.loading,
    required this.onPlace,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return BottomActionDock(
      header: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: AppColors.goldGradient,
            ),
            child: const Icon(Icons.shopping_bag_rounded,
                color: AppColors.onGold, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('В заказе', style: text.labelMedium),
                const SizedBox(height: 2),
                Text(
                  '$count ${_itemsWord(count)}',
                  style: text.headlineMedium,
                ),
              ],
            ),
          ),
        ],
      ),
      child: GoldButton(
        label: 'Оформить заказ',
        icon: Icons.send_rounded,
        loading: loading,
        onPressed: onPlace,
      ),
    );
  }

  String _itemsWord(int n) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return 'позиция';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'позиции';
    }
    return 'позиций';
  }
}

class _SaveTemplateAction extends StatelessWidget {
  final VoidCallback onTap;
  const _SaveTemplateAction({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(999);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: AppColors.gold.withValues(alpha: 0.10),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bookmark_add_outlined,
                    color: AppColors.gold, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Шаблон',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
