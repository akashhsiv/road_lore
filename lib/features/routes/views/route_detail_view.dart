import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/cinematic_image.dart';
import '../../../shared/widgets/detail_chip.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../../shared/widgets/section_header.dart';
import '../../map/widgets/road_lore_map.dart';
import '../../places/widgets/place_card.dart';
import '../providers/route_providers.dart';

class RouteDetailView extends ConsumerWidget {
  const RouteDetailView({required this.routeId, super.key});

  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routeAsync = ref.watch(routeDetailProvider(routeId));
    final pointsAsync = ref.watch(routePointsProvider(routeId));
    final placesAsync = ref.watch(routePlacesProvider(routeId));
    final alongRouteAsync = ref.watch(alongRoutePlacesProvider(routeId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Route Detail'),
        actions: [
          IconButton(
            tooltip: 'Save route',
            onPressed: () async {
              try {
                await ref
                    .read(routeRepositoryProvider)
                    .toggleFavorite(routeId: routeId, shouldFavorite: true);
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Route saved')));
                }
              } catch (error) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(error.toString())));
                }
              }
            },
            icon: const Icon(Icons.favorite_border_rounded),
          ),
          IconButton(
            tooltip: 'Open route on map',
            onPressed: () => context.go('/map?routeId=$routeId'),
            icon: const Icon(Icons.map_rounded),
          ),
        ],
      ),
      body: AsyncValueView(
        value: routeAsync,
        isEmpty: (route) => route == null,
        data: (route) {
          if (route == null) return const SizedBox.shrink();

          return ListView(
            children: [
              ResponsivePage(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CinematicImage(
                      imageUrl: route.imageUrl,
                      height: 330,
                      icon: Icons.alt_route,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              route.title,
                              style: Theme.of(context).textTheme.displaySmall
                                  ?.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              route.summary,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        DetailChip(
                          icon: Icons.timeline_rounded,
                          label: '${route.distanceKm.toStringAsFixed(0)} km',
                        ),
                        DetailChip(
                          icon: Icons.schedule_rounded,
                          label: route.estimatedTimeLabel,
                        ),
                        DetailChip(
                          icon: Icons.hiking_rounded,
                          label: route.difficulty,
                        ),
                        if (route.region != null)
                          DetailChip(
                            icon: Icons.terrain_rounded,
                            label: route.region!,
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      route.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 270,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: RoadLoreMap(
                          routePoints: pointsAsync.asData?.value ?? const [],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SectionHeader(
                      title: 'Attached POIs',
                      subtitle: 'Places connected to this route.',
                      action: TextButton.icon(
                        onPressed: () => context.go('/map?routeId=$routeId'),
                        icon: const Icon(Icons.map_rounded),
                        label: const Text('Map'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AsyncValueView(
                      value: placesAsync,
                      isEmpty: (items) => items.isEmpty,
                      data: (items) => Column(
                        children: [
                          for (final place in items) ...[
                            PlaceCard(place: place, compact: true),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const SectionHeader(
                      title: 'Along This Route',
                      subtitle:
                          'Nearby curated places detected from the route line.',
                    ),
                    const SizedBox(height: 14),
                    AsyncValueView(
                      value: alongRouteAsync,
                      isEmpty: (items) => items.isEmpty,
                      data: (items) {
                        final attachedIds =
                            placesAsync.asData?.value
                                .map((place) => place.id)
                                .toSet() ??
                            const <String>{};
                        final suggestions = items
                            .where(
                              (match) => !attachedIds.contains(match.place.id),
                            )
                            .toList();

                        if (suggestions.isEmpty) {
                          return Text(
                            'All nearby curated places are already attached.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        }

                        return Column(
                          children: [
                            for (final match in suggestions) ...[
                              Card(
                                child: ListTile(
                                  leading: const Icon(Icons.near_me_rounded),
                                  title: Text(match.place.title),
                                  subtitle: Text(
                                    '${match.distanceKm.toStringAsFixed(1)} km from route',
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  onTap: () =>
                                      context.go('/places/${match.place.id}'),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
