create extension if not exists pgcrypto;

do $$
begin
  create type public.app_role as enum ('user', 'admin');
exception
  when duplicate_object then null;
end $$;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role public.app_role not null default 'user',
  is_anonymous boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.profiles (
  user_id uuid primary key references public.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  bio text,
  home_region text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  icon_name text not null default 'place',
  color_hex text not null default '#1C6B58',
  is_visible boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.places (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text not null unique,
  description text not null,
  region text,
  category_id uuid references public.categories(id) on delete set null,
  latitude numeric(10, 7) not null,
  longitude numeric(10, 7) not null,
  hero_image_url text,
  safety_note text,
  tags text[] not null default '{}',
  is_featured boolean not null default false,
  is_visible boolean not null default true,
  created_by uuid references public.users(id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.routes (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text not null unique,
  summary text not null,
  description text not null,
  region text,
  difficulty text not null default 'easy'
    check (difficulty in ('easy', 'moderate', 'hard')),
  route_type text not null default 'scenic',
  distance_km numeric(8, 2) not null default 0,
  estimated_minutes integer not null default 0,
  start_latitude numeric(10, 7),
  start_longitude numeric(10, 7),
  end_latitude numeric(10, 7),
  end_longitude numeric(10, 7),
  thumbnail_url text,
  source_file_url text,
  tags text[] not null default '{}',
  is_scenic boolean not null default true,
  is_featured boolean not null default false,
  is_visible boolean not null default true,
  downloadable boolean not null default false,
  created_by uuid references public.users(id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.route_points (
  id uuid primary key default gen_random_uuid(),
  route_id uuid not null references public.routes(id) on delete cascade,
  latitude numeric(10, 7) not null,
  longitude numeric(10, 7) not null,
  sequence integer not null,
  elevation_meters numeric(8, 2),
  note text,
  created_at timestamptz not null default now(),
  unique (route_id, sequence)
);

create table if not exists public.route_pois (
  route_id uuid not null references public.routes(id) on delete cascade,
  place_id uuid not null references public.places(id) on delete cascade,
  sort_order integer not null default 0,
  note text,
  primary key (route_id, place_id)
);

create table if not exists public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade default auth.uid(),
  target_type text not null check (target_type in ('place', 'route')),
  target_id uuid not null,
  created_at timestamptz not null default now(),
  unique (user_id, target_type, target_id)
);

create table if not exists public.purchases (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade default auth.uid(),
  route_id uuid references public.routes(id) on delete set null,
  amount_cents integer not null default 0,
  currency text not null default 'INR',
  status text not null default 'placeholder'
    check (status in ('placeholder', 'pending', 'paid', 'refunded')),
  provider_reference text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.media (
  id uuid primary key default gen_random_uuid(),
  owner_table text not null check (owner_table in ('places', 'routes', 'banners')),
  owner_id uuid not null,
  storage_path text not null,
  public_url text not null,
  kind text not null default 'image' check (kind in ('image', 'video', 'file')),
  caption text,
  sort_order integer not null default 0,
  created_by uuid references public.users(id) on delete set null default auth.uid(),
  created_at timestamptz not null default now()
);

create table if not exists public.banners (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text,
  image_url text,
  action_label text,
  action_url text,
  is_visible boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.featured_sections (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  section_key text not null unique,
  content_type text not null check (content_type in ('place', 'route', 'mixed')),
  is_visible boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists places_category_idx on public.places(category_id);
create index if not exists places_visible_idx on public.places(is_visible, is_featured);
create index if not exists places_geo_idx on public.places(latitude, longitude);
create index if not exists routes_visible_idx on public.routes(is_visible, is_featured);
create index if not exists route_points_route_idx on public.route_points(route_id, sequence);
create index if not exists favorites_user_idx on public.favorites(user_id);
create index if not exists media_owner_idx on public.media(owner_table, owner_id);

drop trigger if exists set_users_updated_at on public.users;
create trigger set_users_updated_at
before update on public.users
for each row execute function public.set_updated_at();

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

drop trigger if exists set_categories_updated_at on public.categories;
create trigger set_categories_updated_at
before update on public.categories
for each row execute function public.set_updated_at();

drop trigger if exists set_places_updated_at on public.places;
create trigger set_places_updated_at
before update on public.places
for each row execute function public.set_updated_at();

drop trigger if exists set_routes_updated_at on public.routes;
create trigger set_routes_updated_at
before update on public.routes
for each row execute function public.set_updated_at();

drop trigger if exists set_purchases_updated_at on public.purchases;
create trigger set_purchases_updated_at
before update on public.purchases
for each row execute function public.set_updated_at();

drop trigger if exists set_banners_updated_at on public.banners;
create trigger set_banners_updated_at
before update on public.banners
for each row execute function public.set_updated_at();

drop trigger if exists set_featured_sections_updated_at on public.featured_sections;
create trigger set_featured_sections_updated_at
before update on public.featured_sections
for each row execute function public.set_updated_at();

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.users
    where id = auth.uid()
      and role = 'admin'
  );
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, email, is_anonymous)
  values (new.id, new.email, new.email is null)
  on conflict (id) do update
    set email = excluded.email,
        is_anonymous = excluded.is_anonymous;

  insert into public.profiles (user_id, display_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(coalesce(new.email, 'Guest Explorer'), '@', 1))
  )
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

alter table public.users enable row level security;
alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.places enable row level security;
alter table public.routes enable row level security;
alter table public.route_points enable row level security;
alter table public.route_pois enable row level security;
alter table public.favorites enable row level security;
alter table public.purchases enable row level security;
alter table public.media enable row level security;
alter table public.banners enable row level security;
alter table public.featured_sections enable row level security;

create policy "Users can read themselves"
on public.users for select
using (id = auth.uid() or public.is_admin());

create policy "Admins can manage users"
on public.users for all
using (public.is_admin())
with check (public.is_admin());

create policy "Profiles are readable"
on public.profiles for select
using (true);

create policy "Users can update own profile"
on public.profiles for update
using (user_id = auth.uid())
with check (user_id = auth.uid());

create policy "Admins can manage profiles"
on public.profiles for all
using (public.is_admin())
with check (public.is_admin());

create policy "Visible categories are readable"
on public.categories for select
using (is_visible = true or public.is_admin());

create policy "Admins can manage categories"
on public.categories for all
using (public.is_admin())
with check (public.is_admin());

create policy "Visible places are readable"
on public.places for select
using (is_visible = true or public.is_admin());

create policy "Admins can manage places"
on public.places for all
using (public.is_admin())
with check (public.is_admin());

create policy "Visible routes are readable"
on public.routes for select
using (is_visible = true or public.is_admin());

create policy "Admins can manage routes"
on public.routes for all
using (public.is_admin())
with check (public.is_admin());

create policy "Route points follow route visibility"
on public.route_points for select
using (
  public.is_admin()
  or exists (
    select 1 from public.routes
    where routes.id = route_points.route_id
      and routes.is_visible = true
  )
);

create policy "Admins can manage route points"
on public.route_points for all
using (public.is_admin())
with check (public.is_admin());

create policy "Route POIs follow route visibility"
on public.route_pois for select
using (
  public.is_admin()
  or exists (
    select 1 from public.routes
    where routes.id = route_pois.route_id
      and routes.is_visible = true
  )
);

create policy "Admins can manage route POIs"
on public.route_pois for all
using (public.is_admin())
with check (public.is_admin());

create policy "Users can read own favorites"
on public.favorites for select
using (user_id = auth.uid());

create policy "Users can create own favorites"
on public.favorites for insert
with check (user_id = auth.uid());

create policy "Users can delete own favorites"
on public.favorites for delete
using (user_id = auth.uid());

create policy "Users can read own purchases"
on public.purchases for select
using (user_id = auth.uid() or public.is_admin());

create policy "Users can create own purchases"
on public.purchases for insert
with check (user_id = auth.uid());

create policy "Admins can manage purchases"
on public.purchases for all
using (public.is_admin())
with check (public.is_admin());

create policy "Media is readable"
on public.media for select
using (true);

create policy "Admins can manage media"
on public.media for all
using (public.is_admin())
with check (public.is_admin());

create policy "Visible banners are readable"
on public.banners for select
using (is_visible = true or public.is_admin());

create policy "Admins can manage banners"
on public.banners for all
using (public.is_admin())
with check (public.is_admin());

create policy "Visible featured sections are readable"
on public.featured_sections for select
using (is_visible = true or public.is_admin());

create policy "Admins can manage featured sections"
on public.featured_sections for all
using (public.is_admin())
with check (public.is_admin());

insert into public.categories (name, slug, icon_name, color_hex)
values
  ('Scenic View', 'scenic-view', 'landscape', '#1C6B58'),
  ('Food Stop', 'food-stop', 'restaurant', '#E86F2D'),
  ('Safe Stay', 'safe-stay', 'hotel', '#3B6EA8'),
  ('Hidden Spot', 'hidden-spot', 'explore', '#8D5A97'),
  ('Fuel and Essentials', 'fuel-essentials', 'local_gas_station', '#8D8072')
on conflict (slug) do update
set name = excluded.name,
    icon_name = excluded.icon_name,
    color_hex = excluded.color_hex;

insert into public.featured_sections (title, section_key, content_type, sort_order)
values
  ('Featured Routes', 'featured-routes', 'route', 1),
  ('Hidden Places', 'hidden-places', 'place', 2),
  ('Weekend Escapes', 'weekend-escapes', 'mixed', 3)
on conflict (section_key) do update
set title = excluded.title,
    content_type = excluded.content_type,
    sort_order = excluded.sort_order;

insert into storage.buckets (id, name, public, file_size_limit)
values
  ('roadlore-media', 'roadlore-media', true, 10485760),
  ('route-files', 'route-files', true, 52428800)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit;

create policy "Public can read RoadLore storage"
on storage.objects for select
using (bucket_id in ('roadlore-media', 'route-files'));

create policy "Admins can upload RoadLore storage"
on storage.objects for insert
with check (bucket_id in ('roadlore-media', 'route-files') and public.is_admin());

create policy "Admins can update RoadLore storage"
on storage.objects for update
using (bucket_id in ('roadlore-media', 'route-files') and public.is_admin())
with check (bucket_id in ('roadlore-media', 'route-files') and public.is_admin());

create policy "Admins can delete RoadLore storage"
on storage.objects for delete
using (bucket_id in ('roadlore-media', 'route-files') and public.is_admin());

do $$
begin
  alter publication supabase_realtime add table public.places;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.routes;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.route_points;
exception when duplicate_object then null;
end $$;

do $$
begin
  alter publication supabase_realtime add table public.media;
exception when duplicate_object then null;
end $$;
