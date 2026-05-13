import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Product image with cached network loading and graceful gold-gradient
/// initial fallback when [imageUrl] is null or fails to load.
class ProductImage extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;
  final double radius;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 64,
    this.radius = 16,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: shape,
        child: SizedBox(
          width: size,
          height: size,
          child: CachedNetworkImage(
            imageUrl: imageUrl!,
            fit: fit,
            placeholder: (_, _) => _Placeholder(name: name, size: size),
            errorWidget: (_, _, _) => _Placeholder(name: name, size: size),
            fadeInDuration: const Duration(milliseconds: 200),
          ),
        ),
      );
    }

    return _Placeholder(name: name, size: size, radius: radius);
  }
}

class _Placeholder extends StatelessWidget {
  final String name;
  final double size;
  final double radius;
  const _Placeholder({
    required this.name,
    required this.size,
    this.radius = 0,
  });

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius > 0 ? BorderRadius.circular(radius) : null,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.gold.withValues(alpha: 0.18),
            AppColors.goldDeep.withValues(alpha: 0.08),
            AppColors.surfaceContainerHighest,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              foreground: Paint()
                ..shader = AppColors.goldGradient.createShader(
                  Rect.fromLTWH(0, 0, size, size),
                ),
            ),
      ),
    );
  }
}
