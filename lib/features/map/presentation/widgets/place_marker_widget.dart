import 'package:flutter/material.dart';
import '../../../places/domain/models/place.dart';
import '../../../places/domain/models/place_category.dart';
import '../../../../theme/app_colors.dart';

class PlaceMarkerWidget extends StatelessWidget {
  const PlaceMarkerWidget({
    super.key,
    required this.place,
    required this.isSelected,
    required this.zoom,
    required this.onTap,
  });

  final Place place;
  final bool isSelected;
  final double zoom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = isSelected ? 44.0 : (zoom > 15 ? 36.0 : 30.0);
    final color = AppColors.categoryColor(place.category.id);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: isSelected ? 3 : 2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: isSelected ? 12 : 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          place.category.icon,
          color: Colors.white,
          size: size * 0.5,
        ),
      ),
    );
  }
}

class ClusterMarkerWidget extends StatelessWidget {
  const ClusterMarkerWidget({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
      ),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }
}
