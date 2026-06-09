import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/about/views/about_view.dart';
import '../features/admin/views/admin_dashboard_view.dart';
import '../features/admin/views/admin_content_view.dart';
import '../features/admin/views/admin_place_form_view.dart';
import '../features/admin/views/admin_route_form_view.dart';
import '../features/auth/views/login_view.dart';
import '../features/home/views/home_view.dart';
import '../features/map/views/map_view.dart';
import '../features/places/views/place_detail_view.dart';
import '../features/places/views/places_view.dart';
import '../features/profile/views/profile_view.dart';
import '../features/routes/views/route_detail_view.dart';
import '../features/routes/views/routes_view.dart';
import '../shared/widgets/road_lore_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return RoadLoreShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (context, state) => const HomeView()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/routes',
                builder: (context, state) => const RoutesView(),
                routes: [
                  GoRoute(
                    path: ':routeId',
                    builder: (context, state) {
                      return RouteDetailView(
                        routeId: state.pathParameters['routeId']!,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/places',
                builder: (context, state) => const PlacesView(),
                routes: [
                  GoRoute(
                    path: ':placeId',
                    builder: (context, state) {
                      return PlaceDetailView(
                        placeId: state.pathParameters['placeId']!,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/map',
                builder: (context, state) {
                  return MapView(routeId: state.uri.queryParameters['routeId']);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/about',
                builder: (context, state) => const AboutView(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/auth', builder: (context, state) => const LoginView()),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileView(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardView(),
        routes: [
          GoRoute(
            path: 'places/:placeId',
            builder: (context, state) =>
                AdminPlaceFormView(placeId: state.pathParameters['placeId']),
          ),
          GoRoute(
            path: 'routes/:routeId',
            builder: (context, state) =>
                AdminRouteFormView(routeId: state.pathParameters['routeId']),
          ),
          GoRoute(
            path: 'content',
            builder: (context, state) => const AdminContentView(),
          ),
        ],
      ),
    ],
  );
});
