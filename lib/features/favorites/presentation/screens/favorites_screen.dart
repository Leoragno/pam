import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../places/domain/models/place_category.dart';
import '../../../map/presentation/providers/map_provider.dart';
import '../providers/favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.favorites)),
      body: favoritesAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => ErrorStateWidget(
          message: e.toString(),
          onRetry: () => ref.invalidate(favoritesProvider),
        ),
        data: (favorites) {
          if (favorites.isEmpty) {
            return const EmptyStateWidget(
              title: 'Nessun preferito',
              subtitle: 'Salva i luoghi che visiti spesso per trovarli rapidamente.',
              icon: Icons.favorite_border_rounded,
            );
          }
          return ListView.separated(
            itemCount: favorites.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final fav = favorites[index];
              final category = PlaceCategoryX.fromId(fav.category);
              return ListTile(
                leading: CircleAvatar(child: Icon(category.icon)),
                title: Text(fav.placeName),
                subtitle: Text(fav.address ?? '${fav.latitude}, ${fav.longitude}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    await ref.read(favoritesActionsProvider).toggle(
                          fav.toPlace(),
                          true,
                        );
                  },
                ),
                onTap: () {
                  ref.read(mapProvider.notifier).selectPlace(fav.toPlace());
                  context.go('/');
                },
              );
            },
          );
        },
      ),
    );
  }
}
