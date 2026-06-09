import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/cinematic_image.dart';
import '../../../shared/widgets/detail_chip.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../map/widgets/road_lore_map.dart';
import '../providers/place_providers.dart';

class PlaceDetailView extends ConsumerWidget {
  const PlaceDetailView({required this.placeId, super.key});

  final String placeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeAsync = ref.watch(placeDetailProvider(placeId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Place Detail'),
        actions: [
          IconButton(
            tooltip: 'Save place',
            onPressed: () async {
              try {
                await ref
                    .read(placeRepositoryProvider)
                    .toggleFavorite(placeId: placeId, shouldFavorite: true);
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Place saved')));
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
        ],
      ),
      body: AsyncValueView(
        value: placeAsync,
        isEmpty: (place) => place == null,
        data: (place) {
          if (place == null) return const SizedBox.shrink();

          return ListView(
            children: [
              ResponsivePage(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CinematicImage(
                      imageUrl: place.imageUrl,
                      height: 330,
                      icon: Icons.place,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              place.title,
                              style: Theme.of(context).textTheme.displaySmall
                                  ?.copyWith(color: Colors.white),
                            ),
                            if (place.region != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                place.region!,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.86,
                                      ),
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (place.category != null)
                          DetailChip(
                            icon: Icons.local_offer_rounded,
                            label: place.category!.name,
                          ),
                        DetailChip(
                          icon: Icons.pin_drop_rounded,
                          label:
                              '${place.latitude.toStringAsFixed(4)}, ${place.longitude.toStringAsFixed(4)}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      place.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    if (place.safetyNote != null &&
                        place.safetyNote!.trim().isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.health_and_safety_rounded),
                          title: const Text('Safety note'),
                          subtitle: Text(place.safetyNote!),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 260,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: RoadLoreMap(
                          places: [place],
                          onPlaceSelected: (_) {},
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => context.go('/map'),
                      icon: const Icon(Icons.map_rounded),
                      label: const Text('View Nearby Map'),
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
