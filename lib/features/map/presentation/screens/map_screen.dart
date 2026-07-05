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
import '../../../../theme/app_colors.dart';
import '../../../places/domain/models/place_category.dart';
import '../../domain/models/map_viewport.dart';
import '../providers/map_provider.dart';
import '../widgets/category_chips_row.dart';
import '../widgets/map_bottom_sheet.dart';
import '../widgets/place_marker_widget.dart';
import '../widgets/wayra_search_bar.dart';
import '../widgets/user_location_marker.dart';
import '../widgets/nav_top_bar.dart';
import '../widgets/turn_banner.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _mapController = MapController();
  final _sheetController = DraggableScrollableController();
  bool _showTurnBanner = false;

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
    final isNavigating = mapState.isNavigating;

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
      extendBodyBehindAppBar: true,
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
                      width: 64,
                      height: 64,
                      child: UserLocationMarker(bearing: userPos.heading),
                    ),
                  ],
                ),
              if (!isNavigating)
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

          // UI Elements
          if (isNavigating)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: NavTopBar(
                instruction: 'Procedi dritto',
                road: 'Via principale',
                distance: '200',
                icon: Icons.straight_rounded,
              ),
            )
          else
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WayraSearchBar(onTap: () => context.push('/search')),
                  const SizedBox(height: 12),
                  CategoryChipsRow(
                    selected: mapState.categoryFilter,
                    onSelected: ref.read(mapProvider.notifier).setCategoryFilter,
                  ),
                  if (mapState.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                ],
              ),
            ),

          if (_showTurnBanner)
            Positioned(
              top: isNavigating ? 100 : 80,
              left: 0,
              right: 0,
              child: TurnBanner(
                instruction: 'Gira a destra',
                road: 'Via Roma',
                distance: '120',
                icon: Icons.turn_right_rounded,
                onClose: () => setState(() => _showTurnBanner = false),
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
                        16,
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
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
