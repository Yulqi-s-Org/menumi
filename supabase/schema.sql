-- =========================================================
-- Menumi - Skema Database (Idempotent & Backfill-Safe)
-- Jalankan seluruh file ini di Supabase Dashboard > SQL Editor
-- =========================================================

-- ---------- Tabel bahan milik pengguna ----------
create table if not exists public.pantry_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  quantity numeric,
  unit text,
  category text not null default 'Lainnya',
  created_at timestamptz not null default now()
);
alter table public.pantry_items
  add column if not exists category text not null default 'Lainnya';
create index if not exists pantry_items_user_id_idx on public.pantry_items(user_id);

-- ---------- Tabel resep (dikelola tim) ----------
create table if not exists public.recipes (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  image_url text,
  cook_time int,
  servings int,
  steps text[] not null default '{}',
  category text,
  tags text[] not null default '{}',
  suitable_meal_types text[] not null default '{}'
);
alter table public.recipes
  add column if not exists category text;
alter table public.recipes
  add column if not exists tags text[] not null default '{}';
alter table public.recipes
  add column if not exists suitable_meal_types text[] not null default '{}';

-- ---------- Tabel bahan setiap resep ----------
create table if not exists public.recipe_ingredients (
  id uuid primary key default gen_random_uuid(),
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  name text not null,
  quantity_text text
);
create index if not exists recipe_ingredients_recipe_id_idx on public.recipe_ingredients(recipe_id);

-- ---------- Tabel jadwal makan ----------
create table if not exists public.meal_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  date date not null,
  meal_type text not null check (meal_type in ('breakfast', 'lunch', 'dinner')),
  scheduled_time text,
  created_at timestamptz not null default now()
);
alter table public.meal_plans
  add column if not exists scheduled_time text;
create index if not exists meal_plans_user_date_idx on public.meal_plans(user_id, date);
create index if not exists meal_plans_recipe_id_idx on public.meal_plans(recipe_id);

-- ---------- Tabel resep favorit (fitur pendukung) ----------
create table if not exists public.favorite_recipes (
  user_id uuid not null references auth.users(id) on delete cascade,
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, recipe_id)
);
create index if not exists favorite_recipes_user_id_idx on public.favorite_recipes(user_id);
create index if not exists favorite_recipes_recipe_id_idx on public.favorite_recipes(recipe_id);

-- ---------- Tabel daftar belanja (pendukung saja, belum jadi fitur utama) ----------
create table if not exists public.shopping_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  is_checked boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists shopping_items_user_id_idx on public.shopping_items(user_id);

-- =========================================================
-- Row Level Security: user hanya bisa mengakses datanya sendiri
-- Menggunakan (select auth.uid()) untuk optimasi evaluasi per-statement
-- =========================================================
alter table public.pantry_items enable row level security;
drop policy if exists "own pantry" on public.pantry_items;
create policy "own pantry" on public.pantry_items
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

alter table public.meal_plans enable row level security;
drop policy if exists "own meal plans" on public.meal_plans;
create policy "own meal plans" on public.meal_plans
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

alter table public.favorite_recipes enable row level security;
drop policy if exists "own favorite recipes" on public.favorite_recipes;
create policy "own favorite recipes" on public.favorite_recipes
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

alter table public.shopping_items enable row level security;
drop policy if exists "own shopping items" on public.shopping_items;
create policy "own shopping items" on public.shopping_items
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Resep & bahan resep hanya bisa DIBACA oleh user yang login
alter table public.recipes enable row level security;
drop policy if exists "read recipes" on public.recipes;
create policy "read recipes" on public.recipes
  for select to authenticated
  using (true);

alter table public.recipe_ingredients enable row level security;
drop policy if exists "read recipe ingredients" on public.recipe_ingredients;
create policy "read recipe ingredients" on public.recipe_ingredients
  for select to authenticated
  using (true);

-- =========================================================
-- Data API Grants (wajib pada project Supabase dengan opt-in exposure)
-- Katalog resep read-only untuk authenticated; data user dibatasi RLS.
-- =========================================================
grant select on table public.recipes to authenticated;
grant select on table public.recipe_ingredients to authenticated;
grant select, insert, update, delete on table public.recipes to service_role;
grant select, insert, update, delete on table public.recipe_ingredients to service_role;

grant select, insert, update, delete on table public.pantry_items to authenticated, service_role;
grant select, insert, update, delete on table public.meal_plans to authenticated, service_role;
grant select, insert, update, delete on table public.favorite_recipes to authenticated, service_role;
grant select, insert, update, delete on table public.shopping_items to authenticated, service_role;

-- =========================================================
-- Hapus akun (dipanggil dari Flutter: supabase.rpc('delete_user'))
-- Semua data user ikut terhapus karena "on delete cascade".
-- =========================================================
create or replace function public.delete_user()
returns void
language sql
security definer
set search_path = ''
as $$
  delete from auth.users where id = auth.uid();
$$;

revoke execute on function public.delete_user() from public, anon;
grant execute on function public.delete_user() to authenticated;

-- =========================================================
-- Storage bucket publik untuk foto resep (opsional bila tim upload gambar sendiri)
-- =========================================================
insert into storage.buckets (id, name, public)
values ('recipe-images', 'recipe-images', true)
on conflict (id) do nothing;

drop policy if exists "public read recipe images" on storage.objects;
create policy "public read recipe images" on storage.objects
  for select
  using (bucket_id = 'recipe-images');

-- =========================================================
-- Storage bucket publik untuk foto profil pengguna (upsert: SELECT + INSERT + UPDATE + DELETE)
-- =========================================================
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

drop policy if exists "public read avatars" on storage.objects;
create policy "public read avatars" on storage.objects
  for select
  using (bucket_id = 'avatars');

drop policy if exists "own avatar insert" on storage.objects;
create policy "own avatar insert" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "own avatar update" on storage.objects;
create policy "own avatar update" on storage.objects
  for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "own avatar delete" on storage.objects;
create policy "own avatar delete" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
