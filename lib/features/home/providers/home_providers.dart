import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/place_model.dart';
import '../../../models/road_route_model.dart';
import '../../places/providers/place_providers.dart';
import '../../routes/providers/route_providers.dart';

final homeFeaturedRoutesProvider = FutureProvider<List<RoadRouteModel>>((ref) {
  return ref.watch(featuredRoutesProvider.future);
});

final homeFeaturedPlacesProvider = FutureProvider<List<PlaceModel>>((ref) {
  return ref.watch(featuredPlacesProvider.future);
});
