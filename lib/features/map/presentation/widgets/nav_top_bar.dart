import 'package:flutter/material.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../theme/app_colors.dart';

class NavTopBar extends StatelessWidget {
  const NavTopBar({
    super.key,
    required this.instruction,
    required this.road,
    required this.distance,
    required this.icon,
    this.isDriving = true,
  });

  final String instruction;
  final String road;
  final String distance;
  final IconData icon;
  final bool isDriving;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, bottom: 8, left: 16, right: 16),
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      opacity: 0.95,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isDriving ? AppColors.primary : AppColors.secondary).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: (isDriving ? AppColors.primary : AppColors.secondary).withValues(alpha: 0.3)),
            ),
            child: Icon(icon, color: isDriving ? AppColors.primaryDark : AppColors.secondary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  instruction,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  road,
                  style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                distance,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: isDriving ? AppColors.primaryDark : AppColors.secondary,
                ),
              ),
              const Text(
                'metri',
                style: TextStyle(fontSize: 10, color: AppColors.textSecondaryDark),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
