import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/haptics.dart';
import '../../../shared/widgets/app_snack.dart';
import '../../../shared/widgets/glass_card.dart';
import '../data/manager.dart';

class ManagerCard extends ConsumerWidget {
  const ManagerCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final manager = ref.watch(managerProvider);
    final text = Theme.of(context).textTheme;

    return TonalCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ВАШ КОНСЬЕРЖ',
            style: text.labelMedium?.copyWith(
              color: AppColors.goldDeep,
              letterSpacing: 2.2,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _Avatar(name: manager.name, photoUrl: manager.photoUrl),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(manager.name, style: text.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      manager.role,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _ContactButton(
                  icon: Icons.phone_rounded,
                  label: 'Позвонить',
                  primary: true,
                  onTap: () => _call(context, manager.phone),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ContactButton(
                  icon: Icons.chat_bubble_rounded,
                  label: 'WhatsApp',
                  primary: false,
                  onTap: () => _whatsapp(context, manager.whatsappNumber),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _call(BuildContext context, String phone) async {
    Haptics.medium();
    final uri = Uri(scheme: 'tel', path: phone);
    final ok = await launchUrl(uri);
    if (!ok && context.mounted) {
      _showError(context, 'Не удалось открыть звонок');
    }
  }

  Future<void> _whatsapp(BuildContext context, String number) async {
    Haptics.medium();
    final uri = Uri.parse('https://wa.me/$number');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      _showError(context, 'Не удалось открыть WhatsApp');
    }
  }

  void _showError(BuildContext context, String message) {
    if (!context.mounted) return;
    showAppSnack(context, message, kind: AppSnackKind.error);
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final String? photoUrl;
  const _Avatar({required this.name, this.photoUrl});

  @override
  Widget build(BuildContext context) {
    final initials = name
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p.characters.first.toUpperCase())
        .join();

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.goldGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: photoUrl != null
          ? ClipOval(
              child: Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _initialsLabel(context, initials),
              ),
            )
          : _initialsLabel(context, initials),
    );
  }

  Widget _initialsLabel(BuildContext context, String initials) {
    return Center(
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.onGold,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  const _ContactButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    final text = Theme.of(context).textTheme;

    final inner = Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: primary ? AppColors.goldGradient : null,
        color: primary ? null : AppColors.surfaceContainerHighest,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color: primary ? AppColors.onGold : AppColors.gold,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: text.titleMedium?.copyWith(
              color: primary ? AppColors.onGold : AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: inner,
      ),
    );
  }
}
