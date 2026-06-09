# RoadLore Architecture

RoadLore uses a feature-first Flutter structure with small vertical slices.

## Layers

```text
Views
  read providers and render UI

Providers
  expose Riverpod state, dependency injection, realtime streams, and async loads

Repositories
  define app-level operations such as fetch routes, create places, attach POIs

Services
  wrap external systems such as Supabase, Storage, Location, OSM, and ORS

Models
  convert Supabase rows into typed Dart objects
```

## Important Boundaries

- Views do not directly call `Supabase.instance.client`.
- Map widgets receive places and route points as inputs.
- OSM rendering is behind `MapService`.
- OpenRouteService is behind `DirectionsService`.
- Admin access is guarded in-app with `AdminGate` and enforced in the database with RLS.

## MVP Philosophy

This codebase keeps the first version clean and practical:

- no code generation required
- no heavy domain framework
- minimal abstractions where they protect future change
- typed models and repositories for maintainability
- Supabase RLS as the real security boundary
