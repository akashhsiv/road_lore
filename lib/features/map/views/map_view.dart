import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/utils/geo_utils.dart';
import '../../../models/road_route_model.dart';
import '../../../models/route_point_model.dart';
import '../../places/providers/place_providers.dart';
import '../../routes/providers/route_providers.dart';
import '../providers/map_providers.dart';
import '../widgets/road_lore_map.dart';

class MapView extends ConsumerStatefulWidget {
  const MapView({this.routeId, super.key});

  final String? routeId;

  @override
  ConsumerState<MapView> createState() => _MapViewState();
}

class _MapViewState extends ConsumerState<MapView> {
  final _fromController = TextEditingController();
  final _toController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.routeId != null) {
      Future.microtask(() {
        ref.read(selectedMapRouteIdProvider.notifier).state = widget.routeId;
      });
    }
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placesAsync = ref.watch(realtimePlacesProvider);
    final routesAsync = ref.watch(realtimeRoutesProvider);
    final selectedRouteId = ref.watch(selectedMapRouteIdProvider);
    final pointsAsync = selectedRouteId == null
        ? const AsyncData(<RoutePointModel>[])
        : ref.watch(mapRoutePointsProvider(selectedRouteId));
    final currentLocation = ref.watch(currentLocationProvider).asData?.value;
    final planAsync = ref.watch(routePlannerProvider);
    final routePlan = planAsync.asData?.value;

    final places = placesAsync.asData?.value ?? const [];
    final routePoints = pointsAsync.asData?.value ?? const <RoutePointModel>[];
    final activePolyline =
        routePlan?.polyline ?? _latLngFromRoutePoints(routePoints);
    final alongRouteMatches = placesAlongPolyline(
      places: places,
      polyline: activePolyline,
      thresholdKm: 8,
    ).take(8).toList();
    final isBusy =
        placesAsync.isLoading || routesAsync.isLoading || pointsAsync.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('RoadLore Map'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () => context.go('/profile'),
            icon: const Icon(Icons.person_rounded),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              ref.invalidate(realtimePlacesProvider);
              ref.invalidate(realtimeRoutesProvider);
              if (selectedRouteId != null) {
                ref.invalidate(mapRoutePointsProvider(selectedRouteId));
              }
              ref.invalidate(currentLocationProvider);
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          RoadLoreMap(
            places: places,
            routePoints: routePoints,
            routePreview: routePlan?.polyline ?? const [],
            highlightedPlaceIds: alongRouteMatches
                .map((match) => match.place.id)
                .toSet(),
            routeStart: routePlan?.from.coordinate,
            routeEnd: routePlan?.to.coordinate,
            currentLocation: currentLocation,
            onPlaceSelected: (place) => context.go('/places/${place.id}'),
          ),
          Positioned(
            left: 12,
            right: 12,
            top: 12,
            child: _RoutePlannerPanel(
              fromController: _fromController,
              toController: _toController,
              planAsync: planAsync,
              onPlan: _planRoute,
              onClear: () {
                _fromController.clear();
                _toController.clear();
                ref.read(routePlannerProvider.notifier).clear();
              },
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: _CuratedRoutesStrip(
              routesAsync: routesAsync,
              alongRouteMatches: alongRouteMatches,
              selectedRouteId: selectedRouteId,
              onRouteSelected: (route) {
                ref.read(selectedMapRouteIdProvider.notifier).state = route.id;
              },
              onRouteOpened: (route) => context.go('/routes/${route.id}'),
            ),
          ),
          if (isBusy)
            const Positioned(
              left: 12,
              right: 12,
              top: 0,
              child: LinearProgressIndicator(),
            ),
        ],
      ),
    );
  }

  Future<void> _planRoute() async {
    final from = _fromController.text.trim();
    final to = _toController.text.trim();
    if (from.isEmpty || to.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter both from and to locations.')),
      );
      return;
    }

    await ref
        .read(routePlannerProvider.notifier)
        .planRoute(fromQuery: from, toQuery: to);

    final planState = ref.read(routePlannerProvider);
    if (planState.hasError && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(planState.error.toString())));
    }
  }

  List<LatLng> _latLngFromRoutePoints(List<RoutePointModel> points) {
    final ordered = [...points]
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    return ordered
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();
  }
}

class _RoutePlannerPanel extends StatelessWidget {
  const _RoutePlannerPanel({
    required this.fromController,
    required this.toController,
    required this.planAsync,
    required this.onPlan,
    required this.onClear,
  });

  final TextEditingController fromController;
  final TextEditingController toController;
  final AsyncValue<RoutePlan?> planAsync;
  final VoidCallback onPlan;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plan = planAsync.asData?.value;

    return Material(
      color: theme.colorScheme.surface.withValues(alpha: 0.96),
      elevation: 6,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: fromController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.trip_origin_rounded),
                      labelText: 'From',
                      isDense: true,
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: toController,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.flag_rounded),
                      labelText: 'To',
                      isDense: true,
                    ),
                    onSubmitted: (_) => onPlan(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: planAsync.isLoading ? null : onPlan,
                    icon: planAsync.isLoading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.route_rounded),
                    label: const Text('Show Route'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Clear route',
                  onPressed: onClear,
                  icon: const Icon(Icons.clear_rounded),
                ),
              ],
            ),
            if (plan != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    plan.isApproximate
                        ? Icons.info_outline_rounded
                        : Icons.check_circle_rounded,
                    size: 18,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      plan.isApproximate
                          ? 'Approximate preview. Add OPENROUTESERVICE_API_KEY for road-following routes.'
                          : 'Driving route rendered from OpenRouteService.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CuratedRoutesStrip extends StatelessWidget {
  const _CuratedRoutesStrip({
    required this.routesAsync,
    required this.alongRouteMatches,
    required this.selectedRouteId,
    required this.onRouteSelected,
    required this.onRouteOpened,
  });

  final AsyncValue<List<RoadRouteModel>> routesAsync;
  final List<AlongRoutePlace> alongRouteMatches;
  final String? selectedRouteId;
  final ValueChanged<RoadRouteModel> onRouteSelected;
  final ValueChanged<RoadRouteModel> onRouteOpened;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface.withValues(alpha: 0.96),
      elevation: 6,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.admin_panel_settings_rounded,
                  color: theme.colorScheme.secondary,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  'Admin-curated routes',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            routesAsync.when(
              data: (routes) {
                if (routes.isEmpty) {
                  return Text(
                    'Admin-added route overlays will appear here.',
                    style: theme.textTheme.bodySmall,
                  );
                }

                return SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: routes.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final route = routes[index];
                      final selected = route.id == selectedRouteId;
                      return _CuratedRouteTile(
                        route: route,
                        selected: selected,
                        onSelected: () => onRouteSelected(route),
                        onOpened: () => onRouteOpened(route),
                      );
                    },
                  ),
                );
              },
              error: (error, stackTrace) => Text(
                error.toString(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              loading: () => const SizedBox(
                height: 52,
                child: Center(child: LinearProgressIndicator()),
              ),
            ),
            if (alongRouteMatches.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.near_me_rounded,
                    color: theme.colorScheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Places along active line',
                    style: theme.textTheme.titleSmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: alongRouteMatches.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final match = alongRouteMatches[index];
                    return ActionChip(
                      avatar: const Icon(Icons.place_rounded, size: 16),
                      label: Text(
                        '${match.place.title} (${match.distanceKm.toStringAsFixed(1)} km)',
                      ),
                      onPressed: () => context.go('/places/${match.place.id}'),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CuratedRouteTile extends StatelessWidget {
  const _CuratedRouteTile({
    required this.route,
    required this.selected,
    required this.onSelected,
    required this.onOpened,
  });

  final RoadRouteModel route;
  final bool selected;
  final VoidCallback onSelected;
  final VoidCallback onOpened;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onSelected,
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.secondary.withValues(alpha: 0.16)
              : theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.42,
                ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? theme.colorScheme.secondary
                : theme.colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.route_rounded : Icons.alt_route_rounded,
              color: theme.colorScheme.secondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    route.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${route.distanceKm.toStringAsFixed(0)} km - ${route.estimatedTimeLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Route detail',
              onPressed: onOpened,
              icon: const Icon(Icons.open_in_new_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
