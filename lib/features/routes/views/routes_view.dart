import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../../shared/widgets/section_header.dart';
import '../providers/route_providers.dart';
import '../widgets/route_card.dart';

class RoutesView extends ConsumerWidget {
  const RoutesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(routesProvider);
    final search = ref.watch(routeSearchProvider);
    final difficulty = ref.watch(selectedDifficultyProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Curated Routes')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(routesProvider),
        child: ListView(
          children: [
            ResponsivePage(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Roads Worth Taking',
                    subtitle: 'Filtered by scenery, story, stops, and safety.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search routes',
                    ),
                    onChanged: (value) {
                      ref.read(routeSearchProvider.notifier).state = value;
                    },
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in const [
                        null,
                        'easy',
                        'moderate',
                        'hard',
                      ])
                        ChoiceChip(
                          label: Text(item ?? 'All'),
                          selected: difficulty == item,
                          onSelected: (_) {
                            ref
                                    .read(selectedDifficultyProvider.notifier)
                                    .state =
                                item;
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AsyncValueView(
                    value: routes,
                    isEmpty: (items) => items.isEmpty,
                    data: (items) => Column(
                      children: [
                        if (search.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text('${items.length} route results'),
                          ),
                        for (final route in items) ...[
                          RouteCard(route: route),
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
