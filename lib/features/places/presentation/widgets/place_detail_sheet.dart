import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/config/providers.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/glass_container.dart';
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeaderSection(place: place, onClose: onClose),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (opening?.hasReliableStatus == true) ...[
                _StatusBadge(opening!.statusLabel, isOpen: opening.isOpenNow == true),
                const SizedBox(height: 16),
              ],
              _InfoRow(Icons.location_on_rounded, place.displayAddress),
              if (place.phone != null) _InfoRow(Icons.phone_rounded, place.phone!),
              if (place.website != null) _InfoRow(Icons.language_rounded, place.website!),
              if (opening?.raw != null && isExpanded)
                _InfoRow(Icons.schedule_rounded, opening!.raw!),

              const SizedBox(height: 24),

              // Actions Grid
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () => _showNavigationPicker(context, ref),
                      icon: const Icon(Icons.directions_rounded),
                      label: const Text(AppStrings.directions),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: favoriteAsync.when(
                      data: (isFav) => _ActionButton(
                        icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: isFav ? AppColors.error : null,
                        onTap: () async {
                          HapticFeedback.lightImpact();
                          await ref.read(favoritesActionsProvider).toggle(place, isFav);
                        },
                      ),
                      loading: () => const _ActionButton(icon: Icons.favorite_border_rounded, onTap: null),
                      error: (_, __) => _ActionButton(
                        icon: Icons.favorite_border_rounded,
                        onTap: () => ref.read(favoritesActionsProvider).toggle(place, false),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ActionButton(
                    icon: Icons.share_rounded,
                    onTap: () {
                      Share.share('${place.name}\n${place.displayAddress}');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showNavigationPicker(BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();
    final nav = ref.read(navigationServiceProvider);
    final hasWaze = await nav.canLaunchWaze();

    if (!context.mounted) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => GlassContainer(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        padding: const EdgeInsets.only(top: 12, bottom: 32),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.bottom(16),
                decoration: BoxDecoration(
                  color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(AppStrings.selectNavigation, style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              ),
              _NavOption(
                icon: Icons.map_rounded,
                title: AppStrings.googleMaps,
                onTap: () {
                  Navigator.pop(ctx);
                  nav.openDirections(latitude: place.latitude, longitude: place.longitude, app: NavigationApp.googleMaps);
                },
              ),
              if (hasWaze)
                _NavOption(
                  icon: Icons.navigation_rounded,
                  title: AppStrings.waze,
                  onTap: () {
                    Navigator.pop(ctx);
                    nav.openDirections(latitude: place.latitude, longitude: place.longitude, app: NavigationApp.waze);
                  },
                ),
              _NavOption(
                icon: Icons.explore_rounded,
                title: AppStrings.systemDefault,
                onTap: () {
                  Navigator.pop(ctx);
                  nav.openDirections(latitude: place.latitude, longitude: place.longitude, app: NavigationApp.system);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection({required this.place, required this.onClose});
  final Place place;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 140,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.categoryColor(place.category.id),
                AppColors.categoryColor(place.category.id).withValues(alpha: 0.7),
              ],
            ),
          ),
          child: Center(
            child: Icon(place.category.icon, size: 64, color: Colors.white.withValues(alpha: 0.9)),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: GlassContainer(
            shape: BoxShape.circle,
            opacity: 0.3,
            child: IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Theme.of(context).colorScheme.surface,
                  Theme.of(context).colorScheme.surface.withValues(alpha: 0),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      place.category.labelIt,
                      style: TextStyle(
                        color: AppColors.categoryColor(place.category.id),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    if (place.distanceLabel != null) ...[
                      const SizedBox(width: 8),
                      Text('•', style: TextStyle(color: Theme.of(context).hintColor)),
                      const SizedBox(width: 8),
                      Text(place.distanceLabel!, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.onTap, this.color});
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: GlassContainer(
        height: 52,
        borderRadius: BorderRadius.circular(14),
        opacity: 0.1,
        child: Icon(icon, color: color ?? Theme.of(context).colorScheme.onSurface),
      ),
    );
  }
}

class _NavOption extends StatelessWidget {
  const _NavOption({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (isOpen ? AppColors.success : AppColors.error).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: (isOpen ? AppColors.success : AppColors.error).withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOpen ? AppColors.success : AppColors.error,
              boxShadow: [
                BoxShadow(
                  color: (isOpen ? AppColors.success : AppColors.error).withValues(alpha: 0.5),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: isOpen ? AppColors.success : AppColors.error,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 0.5,
            ),
          ),
        ],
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
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: Theme.of(context).hintColor),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4))),
        ],
      ),
    );
  }
}
