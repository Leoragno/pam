-- Wayra Supabase Schema
-- Esegui nel SQL Editor di Supabase o via CLI: supabase db push

-- Profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Favorites
create table if not exists public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  place_id text not null,
  place_name text not null,
  category text not null default 'other',
  latitude double precision not null,
  longitude double precision not null,
  address text,
  created_at timestamptz not null default now(),
  unique (user_id, place_id)
);

alter table public.favorites enable row level security;

create policy "Users can view own favorites"
  on public.favorites for select
  using (auth.uid() = user_id);

create policy "Users can insert own favorites"
  on public.favorites for insert
  with check (auth.uid() = user_id);

create policy "Users can update own favorites"
  on public.favorites for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "Users can delete own favorites"
  on public.favorites for delete
  using (auth.uid() = user_id);

-- Place reports
create table if not exists public.place_reports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  place_id text,
  report_type text not null,
  description text,
  latitude double precision not null,
  longitude double precision not null,
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

alter table public.place_reports enable row level security;

create policy "Users can view own reports"
  on public.place_reports for select
  using (auth.uid() = user_id);

create policy "Users can insert reports"
  on public.place_reports for insert
  with check (auth.uid() = user_id or user_id is null);

create policy "Users can update own reports"
  on public.place_reports for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Place cache (backend / service role only for writes)
create table if not exists public.place_cache (
  id uuid primary key default gen_random_uuid(),
  cache_key text not null unique,
  payload jsonb not null,
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);

alter table public.place_cache enable row level security;

-- Nessun accesso diretto client: gestire via Edge Function con service role
create policy "Deny direct client access to cache"
  on public.place_cache for all
  using (false)
  with check (false);

-- Trigger updated_at su profiles
create or replace function public.handle_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql security definer set search_path = public;

drop trigger if exists profiles_updated_at on public.profiles;
create trigger profiles_updated_at
  before update on public.profiles
  for each row execute function public.handle_updated_at();

-- Auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name', 'Utente Wayra'));
  return new;
end;
$$ language plpgsql security definer set search_path = public;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Index
create index if not exists favorites_user_id_idx on public.favorites(user_id);
create index if not exists place_reports_user_id_idx on public.place_reports(user_id);
create index if not exists place_cache_expires_idx on public.place_cache(expires_at);
