import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../models/category_model.dart';
import '../../../models/banner_model.dart';
import '../../../models/featured_section_model.dart';
import '../../../models/place_model.dart';
import '../../../models/road_route_model.dart';

class AdminStats {
  const AdminStats({
    required this.totalRoutes,
    required this.totalPlaces,
    required this.featuredRoutes,
    required this.featuredPlaces,
  });

  final int totalRoutes;
  final int totalPlaces;
  final int featuredRoutes;
  final int featuredPlaces;
}

final adminStatsProvider = FutureProvider<AdminStats>((ref) async {
  final places = await ref
      .watch(placeRepositoryProvider)
      .fetchPlaces(includeHidden: true);
  final routes = await ref
      .watch(routeRepositoryProvider)
      .fetchRoutes(includeHidden: true);

  return AdminStats(
    totalRoutes: routes.length,
    totalPlaces: places.length,
    featuredRoutes: routes.where((route) => route.isFeatured).length,
    featuredPlaces: places.where((place) => place.isFeatured).length,
  );
});

final adminPlacesProvider = FutureProvider<List<PlaceModel>>((ref) {
  return ref.watch(placeRepositoryProvider).fetchPlaces(includeHidden: true);
});

final adminRoutesProvider = FutureProvider<List<RoadRouteModel>>((ref) {
  return ref.watch(routeRepositoryProvider).fetchRoutes(includeHidden: true);
});

final adminCategoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  return ref.watch(placeRepositoryProvider).fetchCategories();
});

final adminBannersProvider = FutureProvider<List<BannerModel>>((ref) {
  return ref.watch(contentRepositoryProvider).fetchBanners(includeHidden: true);
});

final adminFeaturedSectionsProvider =
    FutureProvider<List<FeaturedSectionModel>>((ref) {
      return ref
          .watch(contentRepositoryProvider)
          .fetchFeaturedSections(includeHidden: true);
    });
