begin;

create extension if not exists pgcrypto;

-- =========================================================
-- AREAS
-- =========================================================

create table if not exists public.areas (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    slug text not null unique,
    description text,
    display_order integer not null default 0,
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    constraint areas_name_not_blank
        check (char_length(trim(name)) > 0),

    constraint areas_slug_format
        check (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$'),

    constraint areas_display_order_nonnegative
        check (display_order >= 0)
);

-- =========================================================
-- POSITIONS
-- =========================================================

create table if not exists public.positions (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    slug text not null unique,
    description text,

    applicability text not null default 'both'
        check (
            applicability in (
                'both',
                'gi_only',
                'no_gi_only',
                'gi_focused',
                'no_gi_focused'
            )
        ),

    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    constraint positions_name_not_blank
        check (char_length(trim(name)) > 0),

    constraint positions_slug_format
        check (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$')
);

-- =========================================================
-- POSITION <-> AREA
-- =========================================================

create table if not exists public.position_areas (
    position_id uuid not null
        references public.positions(id)
        on delete cascade,

    area_id uuid not null
        references public.areas(id)
        on delete cascade,

    parent_position_id uuid
        references public.positions(id)
        on delete restrict,

    display_level text not null
        check (
            display_level in (
                'core',
                'variant',
                'advanced'
            )
        ),

    display_order integer not null default 0,
    is_primary boolean not null default false,
    is_selectable boolean not null default true,

    primary key (
        position_id,
        area_id
    ),

    constraint position_areas_parent_not_self
        check (
            parent_position_id is null
            or parent_position_id <> position_id
        ),

    constraint position_areas_display_order_nonnegative
        check (display_order >= 0)
);

-- =========================================================
-- INDEXES
-- =========================================================

create index if not exists position_areas_area_idx
    on public.position_areas (area_id, display_order);

create index if not exists position_areas_position_idx
    on public.position_areas (position_id);

create index if not exists position_areas_parent_idx
    on public.position_areas (parent_position_id);

-- =========================================================
-- UPDATED_AT
-- =========================================================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

drop trigger if exists areas_set_updated_at on public.areas;

create trigger areas_set_updated_at
before update on public.areas
for each row
execute function public.set_updated_at();

drop trigger if exists positions_set_updated_at on public.positions;

create trigger positions_set_updated_at
before update on public.positions
for each row
execute function public.set_updated_at();

-- =========================================================
-- RLS
-- =========================================================

alter table public.areas enable row level security;
alter table public.positions enable row level security;
alter table public.position_areas enable row level security;

-- =========================================================
-- PUBLIC READ GRANTS
-- =========================================================

grant select
on table
    public.areas,
    public.positions,
    public.position_areas
to anon, authenticated;

-- =========================================================
-- RLS POLICIES
-- =========================================================

drop policy if exists "Public can read active areas" on public.areas;

create policy "Public can read active areas"
on public.areas
for select
to anon, authenticated
using (is_active = true);

drop policy if exists "Public can read active positions" on public.positions;

create policy "Public can read active positions"
on public.positions
for select
to anon, authenticated
using (is_active = true);

drop policy if exists "Public can read position areas" on public.position_areas;

create policy "Public can read position areas"
on public.position_areas
for select
to anon, authenticated
using (
    exists (
        select 1
        from public.positions p
        where p.id = position_areas.position_id
          and p.is_active = true
    )
    and exists (
        select 1
        from public.areas a
        where a.id = position_areas.area_id
          and a.is_active = true
    )
);


commit;