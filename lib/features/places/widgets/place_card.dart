import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../models/place_model.dart';
import '../../../shared/widgets/cinematic_image.dart';
import '../../../shared/widgets/detail_chip.dart';

class PlaceCard extends StatelessWidget {
  const PlaceCard({required this.place, this.compact = false, super.key});

  final PlaceModel place;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/places/${place.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CinematicImage(
              imageUrl: place.imageUrl,
              height: compact ? 132 : 190,
              icon: Icons.place,
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          place.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      if (place.isFeatured)
                        Icon(
                          Icons.stars_rounded,
                          color: theme.colorScheme.secondary,
                          size: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    place.description,
                    maxLines: compact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (place.region != null)
                        DetailChip(
                          icon: Icons.terrain_rounded,
                          label: place.region!,
                        ),
                      if (place.category?.name != null)
                        DetailChip(
                          icon: Icons.local_offer_rounded,
                          label: place.category!.name,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
