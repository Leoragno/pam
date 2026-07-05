import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/config/providers.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../services/navigation_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../../domain/models/place.dart';
import '../../domain/models/place_category.dart';

class PlaceDetailSheet extends ConsumerWidget {
  const PlaceDetailSheet({
    super.key,
    required this.place,
    required this.onClose,
    this.isExpanded = false,
  });

  final Place place;
  final VoidCallback onClose;
  final bool isExpanded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteAsync = ref.watch(isFavoriteProvider(place.id));
    final opening = place.openingHours;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _HeaderImage(place: place),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        place.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: onClose,
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Chiudi',
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(place.category.icon, size: 16, color: AppColors.categoryColor(place.category.id)),
                    const SizedBox(width: 6),
                    Text(place.category.labelIt, style: Theme.of(context).textTheme.bodySmall),
                    if (place.distanceLabel != null) ...[
                      const SizedBox(width: 12),
                      Icon(Icons.near_me_rounded, size: 14, color: Theme.of(context).hintColor),
                      const SizedBox(width: 4),
                      Text(place.distanceLabel!, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ],
                ),
                if (opening?.hasReliableStatus == true) ...[
                  const SizedBox(height: 8),
                  _StatusBadge(opening!.statusLabel, isOpen: opening.isOpenNow == true),
                ],
                const SizedBox(height: 12),
                _InfoRow(Icons.location_on_outlined, place.displayAddress),
                if (place.phone != null) _InfoRow(Icons.phone_outlined, place.phone!),
                if (place.website != null) _InfoRow(Icons.language_rounded, place.website!),
                if (opening?.raw != null && isExpanded)
                  _InfoRow(Icons.schedule_rounded, opening!.raw!),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _showNavigationPicker(context, ref),
                    icon: const Icon(Icons.directions_rounded),
                    label: const Text(AppStrings.directions),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: favoriteAsync.when(
                        data: (isFav) => OutlinedButton.icon(
                          onPressed: () async {
                            HapticFeedback.lightImpact();
                            await ref.read(favoritesActionsProvider).toggle(place, isFav);
                          },
                          icon: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded),
                          label: Text(isFav ? AppStrings.removeFavorite : AppStrings.saveFavorite),
                        ),
                        loading: () => const OutlinedButton(onPressed: null, child: Text('...')),
                        error: (error, stack) => OutlinedButton.icon(
                          onPressed: () => ref.read(favoritesActionsProvider).toggle(place, false),
                          icon: const Icon(Icons.favorite_border_rounded),
                          label: const Text(AppStrings.saveFavorite),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: () {
                        Share.share('${place.name}\n${place.displayAddress}');
                      },
                      icon: const Icon(Icons.share_rounded),
                      tooltip: AppStrings.share,
                    ),
                    IconButton.filledTonal(
                      onPressed: () => context.push('/report', extra: place),
                      icon: const Icon(Icons.flag_outlined),
                      tooltip: AppStrings.reportProblem,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showNavigationPicker(BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();
    final nav = ref.read(navigationServiceProvider);
    final hasWaze = await nav.canLaunchWaze();

    if (!context.mounted) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(AppStrings.selectNavigation, style: Theme.of(ctx).textTheme.titleLarge),
            ),
            ListTile(
              leading: const Icon(Icons.map_rounded),
              title: const Text(AppStrings.googleMaps),
              onTap: () {
                Navigator.pop(ctx);
                nav.openDirections(
                  latitude: place.latitude,
                  longitude: place.longitude,
                  app: NavigationApp.googleMaps,
                );
              },
            ),
            if (hasWaze)
              ListTile(
                leading: const Icon(Icons.navigation_rounded),
                title: const Text(AppStrings.waze),
                onTap: () {
                  Navigator.pop(ctx);
                  nav.openDirections(
                    latitude: place.latitude,
                    longitude: place.longitude,
                    app: NavigationApp.waze,
                  );
                },
              ),
            ListTile(
              leading: const Icon(Icons.explore_rounded),
              title: const Text(AppStrings.systemDefault),
              onTap: () {
                Navigator.pop(ctx);
                nav.openDirections(
                  latitude: place.latitude,
                  longitude: place.longitude,
                  app: NavigationApp.system,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderImage extends StatelessWidget {
  const _HeaderImage({required this.place});
  final Place place;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            AppColors.categoryColor(place.category.id),
            AppColors.categoryColor(place.category.id).withValues(alpha: 0.6),
          ],
        ),
      ),
      child: Center(
        child: Icon(place.category.icon, size: 56, color: Colors.white.withValues(alpha: 0.9)),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.label, {required this.isOpen});
  final String label;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isOpen ? AppColors.success : AppColors.error).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isOpen ? AppColors.success : AppColors.error,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).hintColor),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
