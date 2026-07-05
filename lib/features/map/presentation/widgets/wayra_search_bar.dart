import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../theme/app_colors.dart';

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
            child: Material(
              elevation: 4,
              shadowColor: Colors.black12,
              borderRadius: BorderRadius.circular(28),
              color: Theme.of(context).colorScheme.surface,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(28),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: AppColors.textSecondaryLight),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          AppStrings.searchPlaceholder,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppColors.textSecondaryLight,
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
            child: Material(
              elevation: 4,
              shape: const CircleBorder(),
              color: Theme.of(context).colorScheme.surface,
              child: InkWell(
                onTap: onProfileTap ?? () => context.push('/profile'),
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.person_rounded),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
