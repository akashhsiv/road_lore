import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../models/place_model.dart';
import '../../../models/route_point_model.dart';

class RoadLoreMap extends ConsumerWidget {
  const RoadLoreMap({
    this.places = const [],
    this.routePoints = const [],
    this.routePreview = const [],
    this.highlightedPlaceIds = const {},
    this.routeStart,
    this.routeEnd,
    this.currentLocation,
    this.initialCenter,
    this.initialZoom,
    this.onTap,
    this.onPlaceSelected,
    super.key,
  });

  final List<PlaceModel> places;
  final List<RoutePointModel> routePoints;
  final List<LatLng> routePreview;
  final Set<String> highlightedPlaceIds;
  final LatLng? routeStart;
  final LatLng? routeEnd;
  final LatLng? currentLocation;
  final LatLng? initialCenter;
  final double? initialZoom;
  final ValueChanged<LatLng>? onTap;
  final ValueChanged<PlaceModel>? onPlaceSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapRepository = ref.watch(mapRepositoryProvider);
    final theme = Theme.of(context);
    final polyline = mapRepository.routePolyline(routePoints);
    final plannedPolyline = routePreview;
    final center =
        initialCenter ??
        (plannedPolyline.isNotEmpty
            ? plannedPolyline.first
            : polyline.isNotEmpty
            ? polyline.first
            : places.isNotEmpty
            ? mapRepository.markerForPlace(places.first)
            : mapRepository.defaultCenter);

    final markers = <Marker>[
      for (final place in places)
        Marker(
          point: mapRepository.markerForPlace(place),
          width: highlightedPlaceIds.contains(place.id) ? 52 : 46,
          height: highlightedPlaceIds.contains(place.id) ? 52 : 46,
          child: Tooltip(
            message: place.title,
            child: GestureDetector(
              onTap: () => onPlaceSelected?.call(place),
              child: _PlaceMarker(
                highlighted: highlightedPlaceIds.contains(place.id),
              ),
            ),
          ),
        ),
      if (currentLocation != null)
        Marker(
          point: currentLocation!,
          width: 36,
          height: 36,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
      if (routeStart != null)
        Marker(
          point: routeStart!,
          width: 42,
          height: 42,
          child: _RouteEndpointMarker(
            label: 'A',
            color: theme.colorScheme.primary,
          ),
        ),
      if (routeEnd != null)
        Marker(
          point: routeEnd!,
          width: 42,
          height: 42,
          child: _RouteEndpointMarker(
            label: 'B',
            color: theme.colorScheme.tertiary,
          ),
        ),
    ];

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: initialZoom ?? mapRepository.defaultZoom,
        onTap: onTap == null ? null : (_, point) => onTap!(point),
      ),
      children: [
        TileLayer(
          urlTemplate: mapRepository.tileUrlTemplate,
          userAgentPackageName: mapRepository.userAgentPackageName,
        ),
        if (polyline.length > 1 || plannedPolyline.length > 1)
          PolylineLayer(
            polylines: [
              if (polyline.length > 1)
                Polyline(
                  points: polyline,
                  strokeWidth: 5,
                  color: theme.colorScheme.secondary,
                ),
              if (plannedPolyline.length > 1)
                Polyline(
                  points: plannedPolyline,
                  strokeWidth: 6,
                  color: theme.colorScheme.primary,
                ),
            ],
          ),
        MarkerLayer(markers: markers),
        RichAttributionWidget(
          attributions: [TextSourceAttribution(mapRepository.attribution)],
        ),
      ],
    );
  }
}

class _PlaceMarker extends StatelessWidget {
  const _PlaceMarker({required this.highlighted});

  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlighted
            ? theme.colorScheme.primary
            : theme.colorScheme.secondary,
        shape: BoxShape.circle,
        border: highlighted ? Border.all(color: Colors.white, width: 3) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        highlighted ? Icons.near_me_rounded : Icons.place,
        color: Colors.white,
        size: highlighted ? 24 : 25,
      ),
    );
  }
}

class _RouteEndpointMarker extends StatelessWidget {
  const _RouteEndpointMarker({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
