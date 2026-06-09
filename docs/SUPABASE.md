# Supabase Notes

## Authentication

Supabase Auth owns identity. The `public.users` and `public.profiles` tables are created automatically by the `on_auth_user_created` trigger.

RoadLore roles:

- `user`
- `admin`

Promote an admin manually:

```sql
update public.users
set role = 'admin'
where email = 'admin@example.com';
```

## Realtime

Realtime is enabled for:

- `places`
- `routes`
- `route_points`
- `media`

The Flutter map uses the realtime places provider so admin-created visible places appear on the app map and listings without a rebuild.

## Storage

Buckets:

- `roadlore-media` for place/route thumbnails and galleries
- `route-files` for GPX, KML, and KMZ files

Public reads are allowed. Writes are admin-only through RLS storage policies.

## RLS

Public users and guests can read visible categories, places, routes, banners, and featured sections.

Authenticated users can manage their own favorites and purchases.

Admins can manage content tables and storage objects.
