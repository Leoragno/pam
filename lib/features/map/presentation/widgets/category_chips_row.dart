import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../places/domain/models/place_category.dart';
import '../../../../theme/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';

class CategoryChipsRow extends StatelessWidget {
  const CategoryChipsRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PlaceCategory? selected;
  final ValueChanged<PlaceCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: PlaceCategoryX.filterChips.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = PlaceCategoryX.filterChips[index];
          final isSelected = selected == category;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            child: GlassContainer(
              borderRadius: BorderRadius.circular(20),
              opacity: isSelected ? 0.9 : 0.6,
              blur: 10,
              color: isSelected ? AppColors.primary : null,
              child: InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(isSelected ? null : category);
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        category.icon,
                        size: 18,
                        color: isSelected ? Colors.white : AppColors.categoryColor(category.id),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        category.labelIt,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
