-- Creator Studio database schema. Run in the Supabase SQL editor.
create extension if not exists pgcrypto;

create table if not exists public.site_profile (
  id integer primary key default 1 check (id = 1),
  name text not null default 'Your Name',
  handle text, tagline text, bio text, location text,
  accent text default '#a78bfa', avatar text, hero_image text,
  email text, instagram text, youtube text, twitter text, website text,
  updated_at timestamptz default now()
);

create table if not exists public.portfolio_items (
  id uuid primary key default gen_random_uuid(),
  title text not null, description text default '', image_url text default '',
  category text default '', url text default '', published boolean not null default true,
  sort_order integer not null default 0, created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table if not exists public.site_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null, created_at timestamptz default now()
);

-- SECURITY DEFINER avoids recursive RLS checks on site_admins.
create or replace function public.is_site_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.site_admins where user_id = auth.uid());
$$;
revoke all on function public.is_site_admin() from public;
grant execute on function public.is_site_admin() to anon, authenticated;

alter table public.site_profile enable row level security;
alter table public.portfolio_items enable row level security;
alter table public.site_admins enable row level security;

drop policy if exists "Public can read profile" on public.site_profile;
create policy "Public can read profile" on public.site_profile for select using (true);
drop policy if exists "Public can read published portfolio" on public.portfolio_items;
create policy "Public can read published portfolio" on public.portfolio_items for select using (published = true);

drop policy if exists "Admins manage profile" on public.site_profile;
create policy "Admins manage profile" on public.site_profile for all
using (public.is_site_admin()) with check (public.is_site_admin());

drop policy if exists "Admins manage portfolio" on public.portfolio_items;
create policy "Admins manage portfolio" on public.portfolio_items for all
using (public.is_site_admin()) with check (public.is_site_admin());

drop policy if exists "Users read own admin record" on public.site_admins;
create policy "Users read own admin record" on public.site_admins for select
using (user_id = auth.uid());

insert into public.site_profile (id, name, tagline, bio, email)
values (1, 'Your Name', 'Creator · storyteller · curious mind', 'Write a short introduction about yourself here.', 'hello@example.com')
on conflict (id) do nothing;

-- After the owner registers through the website, run this once with their exact email:
-- insert into public.site_admins (user_id, email)
-- select id, email from auth.users where email = 'owner@example.com'
-- on conflict (user_id) do nothing;
