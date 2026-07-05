import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../places/domain/models/place_category.dart';
import '../../domain/models/map_viewport.dart';
import '../providers/map_provider.dart';
import '../widgets/category_chips_row.dart';
import '../widgets/map_bottom_sheet.dart';
import '../widgets/place_marker_widget.dart';
import '../widgets/wayra_search_bar.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _mapController = MapController();
  final _sheetController = DraggableScrollableController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mapProvider.notifier).initLocation();
      _notifyViewport();
    });
  }

  void _notifyViewport() {
    final camera = _mapController.camera;
    final bounds = camera.visibleBounds;
    final viewport = MapViewport(
      southWest: bounds.southWest,
      northEast: bounds.northEast,
      zoom: camera.zoom,
      center: camera.center,
    );
    ref.read(mapProvider.notifier).onViewportChanged(viewport);
  }

  String _tileUrl(MapStyle style) {
    return style == MapStyle.light
        ? AppConfig.instance.mapTileUrl
        : AppConfig.instance.mapTileUrlDark;
  }

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapProvider);
    final userPos = mapState.userPosition;

    if (mapState.locationFailure?.type.toString().contains('permission') == true) {
      // Show map anyway, banner handled below
    }

    final markers = mapState.places.map((place) {
      return Marker(
        point: place.location,
        width: 48,
        height: 48,
        child: PlaceMarkerWidget(
          place: place,
          isSelected: mapState.selectedPlace?.id == place.id,
          zoom: _mapController.camera.zoom,
          onTap: () {
            ref.read(mapProvider.notifier).selectPlace(place);
            _sheetController.animateTo(
              0.35,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          },
        ),
      );
    }).toList();

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: userPos != null
                  ? LatLng(userPos.latitude, userPos.longitude)
                  : const LatLng(AppConstants.defaultLatitude, AppConstants.defaultLongitude),
              initialZoom: AppConstants.defaultZoom,
              minZoom: AppConstants.minZoom,
              maxZoom: AppConstants.maxZoom,
              onPositionChanged: (pos, hasGesture) {
                if (hasGesture || pos.zoom != mapState.viewport?.zoom) {
                  _notifyViewport();
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _tileUrl(mapState.mapStyle),
                userAgentPackageName: 'com.wayra.app',
              ),
              if (userPos != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(userPos.latitude, userPos.longitude),
                      width: 24,
                      height: 24,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [BoxShadow(blurRadius: 8, color: Colors.black26)],
                        ),
                      ),
                    ),
                  ],
                ),
              MarkerClusterLayerWidget(
                options: MarkerClusterLayerOptions(
                  maxClusterRadius: 60,
                  size: const Size(44, 44),
                  markers: markers,
                  builder: (context, markers) => ClusterMarkerWidget(count: markers.length),
                ),
              ),
            ],
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WayraSearchBar(onTap: () => context.push('/search')),
                const SizedBox(height: 8),
                CategoryChipsRow(
                  selected: mapState.categoryFilter,
                  onSelected: ref.read(mapProvider.notifier).setCategoryFilter,
                ),
                if (mapState.isLoading)
                  const LinearProgressIndicator(minHeight: 2),
                if (mapState.error != null)
                  MaterialBanner(
                    content: Text(mapState.error!.message),
                    actions: [
                      TextButton(
                        onPressed: _notifyViewport,
                        child: const Text(AppStrings.retry),
                      ),
                    ],
                  ),
                if (mapState.fromCache)
                  MaterialBanner(
                    content: const Text('Dati da cache offline'),
                    actions: [
                      TextButton(onPressed: () {}, child: const SizedBox.shrink()),
                    ],
                  ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: MediaQuery.of(context).size.height * 0.22,
            child: Column(
              children: [
                WayraFloatingButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Mia posizione',
                  onPressed: () async {
                    await ref.read(mapProvider.notifier).goToMyLocation();
                    final pos = ref.read(mapProvider).userPosition;
                    if (pos != null) {
                      _mapController.move(
                        LatLng(pos.latitude, pos.longitude),
                        AppConstants.defaultZoom,
                      );
                    }
                  },
                ),
                const SizedBox(height: 8),
                WayraFloatingButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Zoom in',
                  onPressed: () => _mapController.move(
                    _mapController.camera.center,
                    (_mapController.camera.zoom + 1).clamp(AppConstants.minZoom, AppConstants.maxZoom),
                  ),
                ),
                const SizedBox(height: 8),
                WayraFloatingButton(
                  icon: Icons.remove_rounded,
                  tooltip: 'Zoom out',
                  onPressed: () => _mapController.move(
                    _mapController.camera.center,
                    (_mapController.camera.zoom - 1).clamp(AppConstants.minZoom, AppConstants.maxZoom),
                  ),
                ),
                const SizedBox(height: 8),
                WayraFloatingButton(
                  icon: Icons.layers_rounded,
                  tooltip: 'Stile mappa',
                  onPressed: ref.read(mapProvider.notifier).toggleMapStyle,
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: MediaQuery.of(context).size.height * 0.85,
            child: MapBottomSheet(
              selectedPlace: mapState.selectedPlace,
              sheetController: _sheetController,
              onClose: () => ref.read(mapProvider.notifier).selectPlace(null),
              onSuggestionTap: (s) {
                if (s.contains('Ristoranti')) {
                  ref.read(mapProvider.notifier).setCategoryFilter(PlaceCategory.restaurant);
                } else if (s.contains('Parcheggi')) {
                  ref.read(mapProvider.notifier).setCategoryFilter(PlaceCategory.parking);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }
}
