insert into public.places (
  title,
  slug,
  description,
  region,
  category_id,
  latitude,
  longitude,
  safety_note,
  tags,
  is_featured,
  is_visible
)
values
  (
    'Old Manali Riverside Bend',
    'old-manali-riverside-bend',
    'A quiet bend near Old Manali with morning mist, small cafes, and an easy pause before heading deeper into the valley.',
    'Himachal Pradesh',
    (select id from public.categories where slug = 'scenic-view'),
    32.2505000,
    77.1799000,
    'Best visited in daylight. River edges can be slippery after rain.',
    array['river', 'viewpoint', 'slow-travel'],
    true,
    true
  ),
  (
    'Naggar Castle Lunch Stop',
    'naggar-castle-lunch-stop',
    'A heritage stop with valley views, local food options, and a natural break between Manali and Kullu.',
    'Himachal Pradesh',
    (select id from public.categories where slug = 'food-stop'),
    32.1097000,
    77.1635000,
    'Parking gets tight on holidays; arrive early.',
    array['heritage', 'food', 'view'],
    true,
    true
  ),
  (
    'Tirthan Valley Safe Stay Cluster',
    'tirthan-valley-safe-stay-cluster',
    'A practical stay zone for travelers who want quiet homestays, trout cafes, and access to forest-side day trips.',
    'Himachal Pradesh',
    (select id from public.categories where slug = 'safe-stay'),
    31.6400000,
    77.3483000,
    'Confirm road status during monsoon and winter evenings.',
    array['stay', 'homestay', 'valley'],
    false,
    true
  )
on conflict (slug) do update
set description = excluded.description,
    region = excluded.region,
    category_id = excluded.category_id,
    latitude = excluded.latitude,
    longitude = excluded.longitude,
    safety_note = excluded.safety_note,
    tags = excluded.tags,
    is_featured = excluded.is_featured,
    is_visible = excluded.is_visible;

with upserted_route as (
  insert into public.routes (
    title,
    slug,
    summary,
    description,
    region,
    difficulty,
    route_type,
    distance_km,
    estimated_minutes,
    start_latitude,
    start_longitude,
    end_latitude,
    end_longitude,
    tags,
    is_scenic,
    is_featured,
    is_visible
  )
  values (
    'Manali to Tirthan Scenic Detour',
    'manali-to-tirthan-scenic-detour',
    'A slower valley route with riverside stops, heritage pauses, and food-led breaks.',
    'This route favors texture over speed: old roads, quieter bends, food stops, and safe overnight options around Tirthan. It is designed for travelers who want to break the drive into meaningful chapters.',
    'Himachal Pradesh',
    'moderate',
    'scenic',
    96.5,
    240,
    32.2432000,
    77.1892000,
    31.6400000,
    77.3483000,
    array['scenic', 'valley', 'food', 'stay'],
    true,
    true,
    true
  )
  on conflict (slug) do update
  set summary = excluded.summary,
      description = excluded.description,
      distance_km = excluded.distance_km,
      estimated_minutes = excluded.estimated_minutes,
      is_featured = excluded.is_featured
  returning id
)
insert into public.route_points (route_id, latitude, longitude, sequence)
select id, latitude, longitude, sequence
from upserted_route,
     (values
       (32.2432000, 77.1892000, 0),
       (32.1097000, 77.1635000, 1),
       (31.9579000, 77.1095000, 2),
       (31.6400000, 77.3483000, 3)
     ) as points(latitude, longitude, sequence)
on conflict (route_id, sequence) do update
set latitude = excluded.latitude,
    longitude = excluded.longitude;

insert into public.route_pois (route_id, place_id, sort_order)
select routes.id, places.id, row_number() over (order by places.title)
from public.routes
join public.places on places.slug in (
  'old-manali-riverside-bend',
  'naggar-castle-lunch-stop',
  'tirthan-valley-safe-stay-cluster'
)
where routes.slug = 'manali-to-tirthan-scenic-detour'
on conflict (route_id, place_id) do nothing;
