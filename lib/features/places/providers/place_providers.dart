import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../models/category_model.dart';
import '../../../models/place_model.dart';

final placeSearchProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final placeCategoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  return ref.watch(placeRepositoryProvider).fetchCategories();
});

final realtimePlacesProvider = StreamProvider<List<PlaceModel>>((ref) {
  return ref.watch(placeRepositoryProvider).watchVisiblePlaces();
});

final placesProvider = FutureProvider.autoDispose<List<PlaceModel>>((ref) {
  final query = ref.watch(placeSearchProvider);
  final categoryId = ref.watch(selectedCategoryProvider);
  return ref
      .watch(placeRepositoryProvider)
      .fetchPlaces(query: query, categoryId: categoryId);
});

final featuredPlacesProvider = FutureProvider<List<PlaceModel>>((ref) {
  return ref.watch(placeRepositoryProvider).fetchPlaces(featuredOnly: true);
});

final placeDetailProvider = FutureProvider.autoDispose
    .family<PlaceModel?, String>((ref, id) {
      return ref.watch(placeRepositoryProvider).fetchPlace(id);
    });
