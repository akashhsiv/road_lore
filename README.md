# RoadLore

RoadLore is a full-stack Flutter travel route MVP for curated road trips, hidden places, scenic roads, food stops, safe stays, and manually recommended travel paths.

It is intentionally not a fastest-route navigation app. The app is built around traveler-curated intelligence layered on top of maps.

## Stack

- Flutter for Android, iOS, and optional web preview
- Riverpod for state management and dependency injection
- Supabase Auth, PostgreSQL, Storage, and Realtime
- OpenStreetMap via `flutter_map`
- OpenRouteService directions abstraction for future route generation
- Clean, feature-first architecture with repository and service layers

## Project Structure

```text
lib/
  core/                 constants, themes, providers, utils
  features/
    auth/               login, signup, guest browsing
    home/               cinematic discovery surface
    map/                OSM map view, route overlays, direction service
    places/             place listing and detail pages
    routes/             route listing and detail pages
    admin/              role-gated dashboard and CRUD tools
    about/              designed RoadLore brand page
    profile/            account, role, and saved-content surface
  models/               typed Supabase data models
  repositories/         auth, places, routes, maps, content
  services/             Supabase, storage, location, map service
  shared/               reusable UI widgets
  router/               GoRouter navigation graph
supabase/
  migrations/           database schema, RLS, storage, realtime
  seed/                 sample curated content
```

Data flow:

```text
View -> Riverpod Provider -> Repository -> Service -> Supabase/API
```

## Environment

The app reads Supabase credentials from Dart defines and includes local defaults from the values provided for this workspace.

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://ffkrgagwnxbjovqchkoi.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable__QVC8wBelF8sHHXwiLFBsw_sFUjgki_
```

Optional OpenRouteService:

```bash
flutter run --dart-define=OPENROUTESERVICE_API_KEY=your_key
```

## Supabase Setup

Apply the migration in `supabase/migrations/202605110001_initial_schema.sql`, then optionally run `supabase/seed/seed.sql`.

The migration creates:

- `users`, `profiles`
- `categories`, `places`
- `routes`, `route_points`, `route_pois`
- `favorites`, `purchases`
- `media`, `banners`, `featured_sections`
- Storage buckets: `roadlore-media`, `route-files`
- RLS policies for public browsing, user-owned favorites/purchases, and admin-only management
- Realtime publication for places, routes, route points, and media

To promote a user to admin after signup:

```sql
update public.users
set role = 'admin'
where email = 'admin@example.com';
```

## Features Included

- Login, signup, Supabase anonymous guest browsing
- Browse curated routes and hidden places
- Search and category/difficulty filtering
- Route detail pages with metadata, attached POIs, along-route POIs, route overlay, favorite action
- Place detail pages with gallery-ready media model, safety note, map location, favorite action
- OSM map with custom markers, current location, route polylines, realtime admin-added places, From/To route preview, and along-route POI highlights
- Admin dashboard inside the Flutter app with role gate
- Admin place CRUD with image upload and map coordinate picking
- Admin route CRUD with GPX/KML/KMZ parsing, upload storage, manual points, auto distance, and POI attachment
- Content management for banners and featured section visibility
- Designed About Us page with mission, vision, philosophy, story, and explorer aesthetic
- Dark and light Material 3 themes

## Run

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

For Chrome preview:

```bash
flutter run -d chrome
```

## Map Abstraction

Map rendering is isolated behind `MapService` and `MapRepository`. Current rendering uses OpenStreetMap tiles through `OpenStreetMapService`.

Directions are isolated behind `DirectionsService`. The current implementation is `OpenRouteServiceDirections`, so Google Maps directions or Google Maps rendering can be added later by introducing new service implementations and swapping providers.
