import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_gradients.dart';

/// Displays a product photo with a soft blue gradient placeholder fallback.
/// [heroTag] is optional — pass it ONLY from HomeTab -> ProductDetailScreen
/// to avoid duplicate Hero tag collisions across IndexedStack tabs.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    required this.borderRadius,
    this.heroTag,
    this.iconSize = 32,
    this.opacity = 1.0,
  });

  final String? imageUrl;
  final BorderRadius borderRadius;
  final String? heroTag;
  final double iconSize;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.trim().isNotEmpty;

    Widget content = ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppGradients.imagePlaceholder,
        ),
        child: hasImage
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (_, _, _) => _PlaceholderIcon(size: iconSize),
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return _PlaceholderIcon(size: iconSize);
                },
              )
            : _PlaceholderIcon(size: iconSize),
      ),
    );

    if (opacity < 1.0) {
      content = Opacity(opacity: opacity, child: content);
    }

    if (heroTag != null) {
      content = Hero(tag: heroTag!, child: content);
    }

    return content;
  }
}

class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.medication_rounded,
        color: AppColors.primary,
        size: size,
      ),
    );
  }
}
