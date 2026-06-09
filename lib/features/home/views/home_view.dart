import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/cinematic_image.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../../shared/widgets/section_header.dart';
import '../../places/widgets/place_card.dart';
import '../../routes/widgets/route_card.dart';
import '../providers/home_providers.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(homeFeaturedRoutesProvider);
    final places = ref.watch(homeFeaturedPlacesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(homeFeaturedRoutesProvider);
          ref.invalidate(homeFeaturedPlacesProvider);
        },
        child: ListView(
          children: [
            ResponsivePage(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton.filledTonal(
                      tooltip: 'Profile',
                      onPressed: () => context.go('/profile'),
                      icon: const Icon(Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(height: 8),
                  CinematicImage(
                    height: 360,
                    icon: Icons.explore,
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: theme.textTheme.displaySmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppConstants.appTagline,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                onPressed: () => context.go('/routes'),
                                icon: const Icon(Icons.alt_route_rounded),
                                label: const Text('Curated Routes'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => context.go('/map'),
                                icon: const Icon(Icons.map_rounded),
                                label: const Text('Open Map'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(duration: 420.ms).slideY(begin: 0.04),
                  const SizedBox(height: 28),
                  const _HomeStats(),
                  const SizedBox(height: 30),
                  SectionHeader(
                    title: 'Featured Routes',
                    subtitle: 'Scenic paths curated for memorable road time.',
                    action: TextButton(
                      onPressed: () => context.go('/routes'),
                      child: const Text('View all'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AsyncValueView(
                    value: routes,
                    isEmpty: (items) => items.isEmpty,
                    data: (items) => Column(
                      children: [
                        for (final route in items.take(3)) ...[
                          RouteCard(route: route),
                          const SizedBox(height: 14),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionHeader(
                    title: 'Hidden Places',
                    subtitle: 'Food stops, viewpoints, stays, and local finds.',
                    action: TextButton(
                      onPressed: () => context.go('/places'),
                      child: const Text('Explore'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AsyncValueView(
                    value: places,
                    isEmpty: (items) => items.isEmpty,
                    data: (items) => Column(
                      children: [
                        for (final place in items.take(4)) ...[
                          PlaceCard(place: place, compact: true),
                          const SizedBox(height: 14),
                        ],
                      ],
                    ),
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

class _HomeStats extends StatelessWidget {
  const _HomeStats();

  @override
  Widget build(BuildContext context) {
    final stats = const [
      ('Scenic', 'road intelligence'),
      ('Local', 'food and stays'),
      ('Realtime', 'curated updates'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 640;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final stat in stats)
              SizedBox(
                width: isWide
                    ? (constraints.maxWidth - 24) / 3
                    : double.infinity,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stat.$1,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(stat.$2),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
