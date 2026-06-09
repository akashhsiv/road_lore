import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../models/road_route_model.dart';
import '../../../shared/widgets/cinematic_image.dart';
import '../../../shared/widgets/detail_chip.dart';

class RouteCard extends StatelessWidget {
  const RouteCard({required this.route, this.compact = false, super.key});

  final RoadRouteModel route;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/routes/${route.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CinematicImage(
              imageUrl: route.imageUrl,
              height: compact ? 140 : 206,
              icon: Icons.alt_route,
              child: Positioned(
                left: 14,
                bottom: 16,
                right: 14,
                child: Text(
                  route.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    route.summary,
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
