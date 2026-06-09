import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../../shared/widgets/section_header.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_gate.dart';
import '../widgets/admin_metric_card.dart';

class AdminDashboardView extends ConsumerWidget {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(adminStatsProvider);
    final placesAsync = ref.watch(adminPlacesProvider);
    final routesAsync = ref.watch(adminRoutesProvider);

    return AdminGate(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('RoadLore Admin'),
          actions: [
            IconButton(
              tooltip: 'Refresh admin data',
              onPressed: () {
                ref.invalidate(adminStatsProvider);
                ref.invalidate(adminPlacesProvider);
                ref.invalidate(adminRoutesProvider);
              },
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.go('/admin/places/new'),
          icon: const Icon(Icons.add_location_alt_rounded),
          label: const Text('Add Place'),
        ),
        body: ListView(
          children: [
            ResponsivePage(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Command Center',
                    subtitle:
                        'Routes, places, featured content, and analytics placeholders.',
                  ),
                  const SizedBox(height: 16),
                  AsyncValueView(
                    value: statsAsync,
                    data: (stats) => LayoutBuilder(
                      builder: (context, constraints) {
                        final itemWidth = constraints.maxWidth > 640
                            ? (constraints.maxWidth - 12) / 2
                            : double.infinity;
                        return Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            SizedBox(
                              width: itemWidth,
                              child: AdminMetricCard(
                                label: 'Total routes',
                                value: stats.totalRoutes.toString(),
                                icon: Icons.alt_route_rounded,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: AdminMetricCard(
                                label: 'Total places',
                                value: stats.totalPlaces.toString(),
                                icon: Icons.place_rounded,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: AdminMetricCard(
                                label: 'Featured routes',
                                value: stats.featuredRoutes.toString(),
                                icon: Icons.stars_rounded,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: AdminMetricCard(
                                label: 'Featured places',
                                value: stats.featuredPlaces.toString(),
                                icon: Icons.insights_rounded,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        onPressed: () => context.go('/admin/routes/new'),
                        icon: const Icon(Icons.add_road_rounded),
                        label: const Text('Add Route'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/admin/places/new'),
                        icon: const Icon(Icons.add_location_alt_rounded),
                        label: const Text('Add Place'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/admin/content'),
                        icon: const Icon(Icons.dashboard_customize_rounded),
                        label: const Text('Content'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  const SectionHeader(title: 'Routes'),
                  const SizedBox(height: 12),
                  AsyncValueView(
                    value: routesAsync,
                    isEmpty: (items) => items.isEmpty,
                    data: (routes) => Column(
                      children: [
                        for (final route in routes)
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.alt_route_rounded),
                              title: Text(route.title),
                              subtitle: Text(
                                route.isVisible ? 'Visible' : 'Hidden',
                              ),
                              trailing: IconButton(
                                tooltip: 'Edit route',
                                icon: const Icon(Icons.edit_rounded),
                                onPressed: () =>
                                    context.go('/admin/routes/${route.id}'),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const SectionHeader(title: 'Places'),
                  const SizedBox(height: 12),
                  AsyncValueView(
                    value: placesAsync,
                    isEmpty: (items) => items.isEmpty,
                    data: (places) => Column(
                      children: [
                        for (final place in places)
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.place_rounded),
                              title: Text(place.title),
                              subtitle: Text(
                                place.isVisible ? 'Visible' : 'Hidden',
                              ),
                              trailing: IconButton(
                                tooltip: 'Edit place',
                                icon: const Icon(Icons.edit_rounded),
                                onPressed: () =>
                                    context.go('/admin/places/${place.id}'),
                              ),
                            ),
                          ),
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
