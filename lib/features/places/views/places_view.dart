import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../../shared/widgets/section_header.dart';
import '../providers/place_providers.dart';
import '../widgets/place_card.dart';

class PlacesView extends ConsumerWidget {
  const PlacesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(placesProvider);
    final categories = ref.watch(placeCategoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Hidden Places')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(placesProvider);
          ref.invalidate(placeCategoriesProvider);
        },
        child: ListView(
          children: [
            ResponsivePage(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    title: 'Local Stops',
                    subtitle:
                        'Curated food, viewpoints, stays, and field notes.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      hintText: 'Search places',
                    ),
                    onChanged: (value) {
                      ref.read(placeSearchProvider.notifier).state = value;
                    },
                  ),
                  const SizedBox(height: 12),
                  categories.when(
                    data: (items) => SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('All'),
                              selected: selectedCategory == null,
                              onSelected: (_) {
                                ref
                                        .read(selectedCategoryProvider.notifier)
                                        .state =
                                    null;
                              },
                            ),
                          ),
                          for (final category in items)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(category.name),
                                selected: selectedCategory == category.id,
                                onSelected: (_) {
                                  ref
                                      .read(selectedCategoryProvider.notifier)
                                      .state = category
                                      .id;
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    error: (error, stackTrace) => const SizedBox.shrink(),
                    loading: () => const LinearProgressIndicator(),
                  ),
                  const SizedBox(height: 18),
                  AsyncValueView(
                    value: places,
                    isEmpty: (items) => items.isEmpty,
                    data: (items) => Column(
                      children: [
                        for (final place in items) ...[
                          PlaceCard(place: place),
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
