import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';

/// Foto makanan berbentuk lingkaran dengan caching disk/memori,
/// bingkai aksen crimson/putih, dan tampilan fallback ilustratif saat offline.
class FoodPhotoCircle extends StatelessWidget {
  const FoodPhotoCircle({
    super.key,
    required this.size,
    required this.fallbackColor,
    required this.fallbackIcon,
    this.imageUrl,
    this.ringColor,
    this.ringWidth = 0,
    this.showInnerWhiteRim = false,
  });

  final double size;
  final Color fallbackColor;
  final IconData fallbackIcon;
  final String? imageUrl;
  final Color? ringColor;
  final double ringWidth;
  final bool showInnerWhiteRim;

  @override
  Widget build(BuildContext context) {
    final rimPadding = showInnerWhiteRim ? 3.5 : 0.0;
    final innerSize = (size - (ringWidth * 2) - (rimPadding * 2)).clamp(
      1.0,
      size,
    );

    Widget fallback() => _FoodFallbackPlate(
          size: innerSize,
          color: fallbackColor,
          icon: fallbackIcon,
        );

    Widget content = fallback();
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      content = CachedNetworkImage(
        imageUrl: imageUrl!,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        placeholder: (_, _) => fallback(),
        errorWidget: (_, _, _) => fallback(),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ringColor ?? Colors.transparent,
        boxShadow: ringWidth > 0
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      padding: EdgeInsets.all(ringWidth),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: showInnerWhiteRim ? Colors.white : Colors.transparent,
        ),
        padding: EdgeInsets.all(rimPadding),
        child: ClipOval(
          child: SizedBox.expand(child: content),
        ),
      ),
    );
  }
}

class _FoodFallbackPlate extends StatelessWidget {
  const _FoodFallbackPlate({
    required this.size,
    required this.color,
    required this.icon,
  });

  final double size;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Color.lerp(color, Colors.white, 0.35) ?? color,
            color,
            Color.lerp(color, Colors.black, 0.25) ?? color,
          ],
          stops: const [0.0, 0.65, 1.0],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: size * 0.42,
          color: Colors.white.withValues(alpha: 0.92),
        ),
      ),
    );
  }
}
