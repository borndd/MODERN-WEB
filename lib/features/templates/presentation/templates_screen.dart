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
import '../application/templates_controller.dart';
import '../data/models/cart_template.dart';

class TemplatesScreen extends ConsumerWidget {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(templatesControllerProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _TopBar(onBack: () => context.pop()),
              Expanded(
                child: templates.isEmpty
                    ? _EmptyState(text: text)
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                            20, 8, 20, AppLayout.bottomScrollPadding(context)),
                        itemCount: templates.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _TemplateTile(
                          template: templates[i],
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
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Material(
            color: AppColors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(14),
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(Icons.arrow_back_rounded,
                    color: AppColors.onSurfaceVariant, size: 20),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'МОИ ШАБЛОНЫ',
                  style: text.labelMedium?.copyWith(
                    color: AppColors.goldDeep,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text('Обычный заказ', style: text.headlineMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateTile extends ConsumerWidget {
  final CartTemplate template;
  const _TemplateTile({required this.template});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFmt = DateFormat('d MMM yyyy', 'ru_RU');
    final text = Theme.of(context).textTheme;

    return TonalCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: AppColors.gold.withValues(alpha: 0.10),
                ),
                child: const Icon(Icons.bookmark_rounded,
                    color: AppColors.gold),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(template.name, style: text.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      '${template.itemsCount} ${_itemsWord(template.itemsCount)} • ${dateFmt.format(template.createdAt)}',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _confirmDelete(context, ref),
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.onSurfaceMuted, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final line in template.lines.take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.goldDeep,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      line.productName,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '×${_qtyFmt(line.quantity)} ${line.unitLabel}',
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
          if (template.lines.length > 3)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'и ещё ${template.lines.length - 3}…',
                style: text.bodySmall?.copyWith(color: AppColors.gold),
              ),
            ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _RepeatButton(template: template),
            ],
          ),
        ],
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

  String _qtyFmt(double q) =>
      q == q.truncate() ? q.toInt().toString() : q.toString();

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Удалить шаблон?'),
        content: Text('Шаблон «${template.name}» будет удалён.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.ruby),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (ok == true) {
      Haptics.medium();
      await ref.read(templatesControllerProvider.notifier).remove(template.id);
    }
  }
}

class _RepeatButton extends ConsumerStatefulWidget {
  final CartTemplate template;
  const _RepeatButton({required this.template});

  @override
  ConsumerState<_RepeatButton> createState() => _RepeatButtonState();
}

class _RepeatButtonState extends ConsumerState<_RepeatButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: _busy ? null : _apply,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: AppColors.goldGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_busy)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                )
              else
                const Icon(Icons.refresh_rounded,
                    color: AppColors.onGold, size: 18),
              const SizedBox(width: 6),
              Text(
                'Повторить',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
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

  Future<void> _apply() async {
    setState(() => _busy = true);
    Haptics.medium();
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
      Haptics.heavy();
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

class _EmptyState extends StatelessWidget {
  final TextTheme text;
  const _EmptyState({required this.text});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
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
              child: const Icon(Icons.bookmark_outline_rounded,
                  color: AppColors.gold, size: 42),
            ),
            const SizedBox(height: 18),
            Text('Ещё нет шаблонов', style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Соберите корзину и сохраните её как шаблон — потом повторите заказ одной кнопкой.',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
