import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class ProductThumbnail extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final Color backgroundColor;
  final double iconSize;

  const ProductThumbnail({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.backgroundColor = AppTheme.placeholderBg,
    this.iconSize = 32,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        color: backgroundColor,
        child: imageUrl != null && imageUrl!.isNotEmpty
            ? Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Center(
      child: Icon(
        Icons.toys_outlined,
        size: iconSize,
        color: AppTheme.pinkAccent,
      ),
    );
  }
}
