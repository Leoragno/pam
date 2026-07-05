import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../domain/models/search_result.dart';
import '../../../places/domain/models/place_category.dart';
import '../providers/search_provider.dart';
import '../../../map/presentation/providers/map_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
    _controller.addListener(_onQueryChanged);
  }

  void _onQueryChanged() {
    final query = _controller.text;
    if (query.length >= 2) {
      final mapState = ref.read(mapProvider);
      final userLoc = mapState.userPosition != null
          ? LatLng(mapState.userPosition!.latitude, mapState.userPosition!.longitude)
          : null;
      ref.read(searchProvider.notifier).search(query, userLocation: userLoc);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _controller,
          focusNode: _focusNode,
          decoration: const InputDecoration(
            hintText: AppStrings.searchPlaceholder,
            border: InputBorder.none,
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (q) {
            final userLoc = ref.read(mapProvider).userPosition;
            ref.read(searchProvider.notifier).search(
                  q,
                  userLocation: userLoc != null
                      ? LatLng(userLoc.latitude, userLoc.longitude)
                      : null,
                );
          },
        ),
      ),
      body: _buildBody(searchState),
    );
  }

  Widget _buildBody(SearchState state) {
    if (state.isLoading) return const LoadingIndicator(message: AppStrings.loading);
    if (state.error != null) {
      return ErrorStateWidget(
        message: state.error!,
        onRetry: () => ref.read(searchProvider.notifier).search(_controller.text),
      );
    }
    if (_controller.text.length < 2) {
      return ListView(
        children: [
          if (state.history.isNotEmpty) ...[
            const ListTile(title: Text(AppStrings.recentSearches, style: TextStyle(fontWeight: FontWeight.w600))),
            ...state.history.map(
              (h) => ListTile(
                leading: const Icon(Icons.history_rounded),
                title: Text(h),
                onTap: () {
                  _controller.text = h;
                  _onQueryChanged();
                },
              ),
            ),
          ],
        ],
      );
    }
    if (state.results.isEmpty) {
      return const EmptyStateWidget(title: AppStrings.noResults);
    }

    final places = state.results.where((r) => r.type == SearchResultType.place).toList();
    final addresses = state.results.where((r) => r.type == SearchResultType.address).toList();
    final cities = state.results.where((r) => r.type == SearchResultType.city).toList();

    return ListView(
      children: [
        if (places.isNotEmpty) ...[
          const _SectionHeader(AppStrings.placesSection),
          ...places.map((r) => _ResultTile(result: r, onTap: () => _openOnMap(r))),
        ],
        if (addresses.isNotEmpty) ...[
          const _SectionHeader(AppStrings.addressesSection),
          ...addresses.map((r) => _ResultTile(result: r, onTap: () => _openOnMap(r))),
        ],
        if (cities.isNotEmpty) ...[
          const _SectionHeader(AppStrings.citiesSection),
          ...cities.map((r) => _ResultTile(result: r, onTap: () => _openOnMap(r))),
        ],
      ],
    );
  }

  void _openOnMap(SearchResult result) {
    ref.read(mapProvider.notifier).selectPlace(result.place);
    context.pop();
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(title, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.result, required this.onTap});
  final SearchResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        child: Icon(result.place.category.icon, size: 20),
      ),
      title: Text(result.title),
      subtitle: Text(
        [result.typeLabel, result.place.distanceLabel, result.subtitle]
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.map_rounded),
      onTap: onTap,
    );
  }
}
