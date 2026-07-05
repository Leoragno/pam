import 'package:flutter/material.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../places/domain/models/place.dart';
import '../../../places/presentation/widgets/place_detail_sheet.dart';

class MapBottomSheet extends StatelessWidget {
  const MapBottomSheet({
    super.key,
    required this.selectedPlace,
    required this.onSuggestionTap,
    required this.onClose,
    required this.sheetController,
  });

  final Place? selectedPlace;
  final void Function(String suggestion) onSuggestionTap;
  final VoidCallback onClose;
  final DraggableScrollableController sheetController;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: sheetController,
      initialChildSize: selectedPlace != null ? 0.35 : 0.18,
      minChildSize: 0.12,
      maxChildSize: 0.85,
      snap: true,
      snapSizes: const [0.18, 0.35, 0.85],
      builder: (context, scrollController) {
        return Material(
          elevation: 8,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          color: Theme.of(context).colorScheme.surface,
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.zero,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (selectedPlace != null)
                PlaceDetailSheet(
                  place: selectedPlace!,
                  onClose: onClose,
                  isExpanded: true,
                )
              else
                _SuggestionsContent(onSuggestionTap: onSuggestionTap),
            ],
          ),
        );
      },
    );
  }
}

class _SuggestionsContent extends StatelessWidget {
  const _SuggestionsContent({required this.onSuggestionTap});
  final void Function(String) onSuggestionTap;

  @override
  Widget build(BuildContext context) {
    final suggestions = [
      AppStrings.exploreNearby,
      AppStrings.popularRestaurants,
      AppStrings.availableParking,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Scopri',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          ...suggestions.map(
            (s) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  s.contains('Ristoranti')
                      ? Icons.restaurant_rounded
                      : s.contains('Parcheggi')
                          ? Icons.local_parking_rounded
                          : Icons.explore_rounded,
                ),
              ),
              title: Text(s),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => onSuggestionTap(s),
            ),
          ),
        ],
      ),
    );
  }
}
