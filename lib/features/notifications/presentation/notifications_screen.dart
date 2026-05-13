import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/layout.dart';
import '../../../shared/widgets/ambient_background.dart';
import '../../../shared/widgets/glass_card.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
                20, 16, 20, AppLayout.bottomScrollPadding(context)),
            children: [
              Text('Уведомления', style: text.displayMedium),
              const SizedBox(height: 6),
              Text(
                'Обновления по вашим заказам и движениям склада',
                style: text.bodyMedium
                    ?.copyWith(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 28),
              TonalCard(
                padding:
                    const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.gold.withValues(alpha: 0.10),
                      ),
                      child: const Icon(Icons.notifications_none_rounded,
                          color: AppColors.gold, size: 36),
                    ),
                    const SizedBox(height: 16),
                    Text('Пока всё спокойно',
                        style: text.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Как только заказ сменит статус или появится важное событие — увидите здесь.',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
