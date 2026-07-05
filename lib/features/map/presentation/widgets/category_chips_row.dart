import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../places/domain/models/place_category.dart';
import '../../../../theme/app_colors.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: PlaceCategoryX.filterChips.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = PlaceCategoryX.filterChips[index];
          final isSelected = selected == category;
          return FilterChip(
            label: Text(category.labelIt),
            selected: isSelected,
            showCheckmark: false,
            avatar: Icon(
              category.icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.categoryColor(category.id),
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : null,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            ),
            selectedColor: AppColors.chipSelected,
            backgroundColor: isDark ? AppColors.chipUnselectedDark : AppColors.chipUnselected,
            onSelected: (_) {
              HapticFeedback.selectionClick();
              onSelected(isSelected ? null : category);
            },
          );
        },
      ),
    );
  }
}
