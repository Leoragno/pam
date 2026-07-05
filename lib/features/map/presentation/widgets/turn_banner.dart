import 'package:flutter/material.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../../theme/app_colors.dart';

class TurnBanner extends StatelessWidget {
  const TurnBanner({
    super.key,
    required this.instruction,
    required this.road,
    required this.distance,
    required this.icon,
    this.isDriving = true,
    required this.onClose,
  });

  final String instruction;
  final String road;
  final String distance;
  final IconData icon;
  final bool isDriving;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: GlassContainer(
          borderRadius: BorderRadius.circular(20),
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: (isDriving ? AppColors.primary : AppColors.secondary).withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      instruction,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      road,
                      style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 12),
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
                      fontSize: 18,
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
              const SizedBox(width: 8),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
