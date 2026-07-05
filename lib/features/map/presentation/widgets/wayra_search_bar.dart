import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../theme/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';

class WayraSearchBar extends StatelessWidget {
  const WayraSearchBar({
    super.key,
    required this.onTap,
    this.onProfileTap,
  });

  final VoidCallback onTap;
  final VoidCallback? onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: GlassContainer(
              borderRadius: BorderRadius.circular(20),
              opacity: 0.8,
              blur: 20,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.search_rounded, color: AppColors.primaryDark, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          AppStrings.searchPlaceholder,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            label: AppStrings.profile,
            button: true,
            child: GlassContainer(
              borderRadius: BorderRadius.circular(16),
              opacity: 0.8,
              blur: 20,
              child: InkWell(
                onTap: onProfileTap ?? () => context.push('/profile'),
                borderRadius: BorderRadius.circular(16),
                child: const SizedBox(
                  width: 52,
                  height: 52,
                  child: Icon(Icons.person_rounded, color: AppColors.primaryDark),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
