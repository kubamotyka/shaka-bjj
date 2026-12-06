begin;

-- Shaka BJJ
-- 001 - Complete initial database schema
--
-- File order after this migration:
-- 002_seed_standing.sql
-- 003_seed_guard.sql
-- 004_seed_guard_passing.sql
-- 005_seed_control.sql
-- 006_seed_back_control.sql
-- 007_seed_turtle.sql
-- 008_seed_leg_entanglements.sql
-- 009_seed_submission_control.sql
-- 010_seed_initial_content.sql

create extension if not exists pgcrypto;

-- =========================================================
-- SHARED UPDATED_AT TRIGGER FUNCTION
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
-- A position may belong to multiple areas. Its parent and
-- display level are specific to the area assignment.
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
        check (display_level in ('core', 'variant', 'advanced')),
    display_order integer not null default 0,
    is_primary boolean not null default false,
    is_selectable boolean not null default true,

    primary key (position_id, area_id),

    constraint position_areas_parent_not_self
        check (
            parent_position_id is null
            or parent_position_id <> position_id
        ),
    constraint position_areas_display_order_nonnegative
        check (display_order >= 0)
);

-- =========================================================
-- POSITION ALIASES
-- =========================================================

create table if not exists public.position_aliases (
    id uuid primary key default gen_random_uuid(),
    position_id uuid not null
        references public.positions(id)
        on delete cascade,
    alias text not null,
    language_code varchar(10) not null default 'en',
    is_abbreviation boolean not null default false,
    created_at timestamptz not null default now(),

    constraint position_aliases_alias_not_blank
        check (char_length(trim(alias)) > 0),
    constraint position_aliases_unique
        unique (alias, language_code)
);

-- =========================================================
-- TECHNIQUES
-- =========================================================

create table if not exists public.techniques (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    slug text not null unique,
    description text,
    technique_type text not null
        check (
            technique_type in (
                'submission',
                'sweep',
                'takedown',
                'pass',
                'escape',
                'reversal',
                'transition',
                'control',
                'defense'
            )
        ),
    difficulty text not null default 'beginner'
        check (difficulty in ('beginner', 'intermediate', 'advanced')),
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
    status text not null default 'draft'
        check (
            status in (
                'draft',
                'pending',
                'published',
                'rejected',
                'archived'
            )
        ),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    constraint techniques_name_not_blank
        check (char_length(trim(name)) > 0),
    constraint techniques_slug_format
        check (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$')
);

-- =========================================================
-- TECHNIQUE <-> POSITION
-- Supports multiple start/end/related positions and stores
-- the performer's perspective for each relationship.
-- =========================================================

create table if not exists public.technique_positions (
    technique_id uuid not null
        references public.techniques(id)
        on delete cascade,
    position_id uuid not null
        references public.positions(id)
        on delete cascade,
    relation_type text not null
        check (relation_type in ('start', 'end', 'related')),
    perspective text not null default 'neutral'
        check (perspective in ('top', 'bottom', 'neutral')),
    is_primary boolean not null default false,
    display_order integer not null default 0,

    primary key (technique_id, position_id, relation_type),

    constraint technique_positions_display_order_nonnegative
        check (display_order >= 0)
);

-- =========================================================
-- VIDEOS
-- =========================================================

create table if not exists public.videos (
    id uuid primary key default gen_random_uuid(),
    youtube_video_id text not null unique,
    title text,
    channel_name text,
    language_code varchar(10) not null default 'en',
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    constraint videos_youtube_id_not_blank
        check (char_length(trim(youtube_video_id)) > 0)
);

-- =========================================================
-- TECHNIQUE <-> VIDEO
-- start_seconds/end_seconds are nullable. NULL/NULL means
-- the entire video is relevant to the technique.
-- =========================================================

create table if not exists public.technique_videos (
    id uuid primary key default gen_random_uuid(),
    technique_id uuid not null
        references public.techniques(id)
        on delete cascade,
    video_id uuid not null
        references public.videos(id)
        on delete cascade,
    start_seconds integer,
    end_seconds integer,
    notes text,
    display_order integer not null default 0,
    is_primary boolean not null default false,
    created_at timestamptz not null default now(),

    constraint technique_videos_start_nonnegative
        check (start_seconds is null or start_seconds >= 0),
    constraint technique_videos_end_nonnegative
        check (end_seconds is null or end_seconds >= 0),
    constraint technique_videos_valid_range
        check (
            end_seconds is null
            or start_seconds is null
            or end_seconds > start_seconds
        ),
    constraint technique_videos_display_order_nonnegative
        check (display_order >= 0)
);

-- =========================================================
-- INDEXES AND UNIQUENESS
-- =========================================================

create index if not exists position_areas_area_idx
    on public.position_areas(area_id, display_order);
create index if not exists position_areas_position_idx
    on public.position_areas(position_id);
create index if not exists position_areas_parent_idx
    on public.position_areas(parent_position_id);
create index if not exists position_aliases_position_idx
    on public.position_aliases(position_id);
create index if not exists position_aliases_alias_idx
    on public.position_aliases(alias);
create index if not exists techniques_status_idx
    on public.techniques(status);
create index if not exists techniques_type_idx
    on public.techniques(technique_type);
create index if not exists technique_positions_position_idx
    on public.technique_positions(position_id);
create index if not exists technique_positions_technique_idx
    on public.technique_positions(technique_id);
create index if not exists technique_videos_technique_idx
    on public.technique_videos(technique_id);
create index if not exists technique_videos_video_idx
    on public.technique_videos(video_id);

create unique index if not exists technique_videos_full_video_unique
    on public.technique_videos(technique_id, video_id)
    where start_seconds is null and end_seconds is null;

create unique index if not exists technique_videos_segment_unique
    on public.technique_videos(
        technique_id,
        video_id,
        start_seconds,
        end_seconds
    )
    where start_seconds is not null;

-- =========================================================
-- UPDATED_AT TRIGGERS
-- =========================================================

drop trigger if exists areas_set_updated_at on public.areas;
create trigger areas_set_updated_at
before update on public.areas
for each row execute function public.set_updated_at();

drop trigger if exists positions_set_updated_at on public.positions;
create trigger positions_set_updated_at
before update on public.positions
for each row execute function public.set_updated_at();

drop trigger if exists techniques_set_updated_at on public.techniques;
create trigger techniques_set_updated_at
before update on public.techniques
for each row execute function public.set_updated_at();

drop trigger if exists videos_set_updated_at on public.videos;
create trigger videos_set_updated_at
before update on public.videos
for each row execute function public.set_updated_at();

-- =========================================================
-- ROW LEVEL SECURITY
-- =========================================================

alter table public.areas enable row level security;
alter table public.positions enable row level security;
alter table public.position_areas enable row level security;
alter table public.position_aliases enable row level security;
alter table public.techniques enable row level security;
alter table public.technique_positions enable row level security;
alter table public.videos enable row level security;
alter table public.technique_videos enable row level security;

-- =========================================================
-- PUBLIC READ GRANTS
-- Write permissions are intentionally not granted here.
-- =========================================================

grant select on table
    public.areas,
    public.positions,
    public.position_areas,
    public.position_aliases,
    public.techniques,
    public.technique_positions,
    public.videos,
    public.technique_videos
to anon, authenticated;

-- =========================================================
-- PUBLIC READ POLICIES
-- =========================================================

drop policy if exists "Public can read active areas" on public.areas;
create policy "Public can read active areas"
on public.areas for select to anon, authenticated
using (is_active = true);

drop policy if exists "Public can read active positions" on public.positions;
create policy "Public can read active positions"
on public.positions for select to anon, authenticated
using (is_active = true);

drop policy if exists "Public can read position areas" on public.position_areas;
create policy "Public can read position areas"
on public.position_areas for select to anon, authenticated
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

drop policy if exists "Public can read aliases" on public.position_aliases;
create policy "Public can read aliases"
on public.position_aliases for select to anon, authenticated
using (
    exists (
        select 1
        from public.positions p
        where p.id = position_aliases.position_id
          and p.is_active = true
    )
);

drop policy if exists "Public can read published techniques" on public.techniques;
create policy "Public can read published techniques"
on public.techniques for select to anon, authenticated
using (status = 'published');

drop policy if exists "Public can read technique positions" on public.technique_positions;
create policy "Public can read technique positions"
on public.technique_positions for select to anon, authenticated
using (
    exists (
        select 1
        from public.techniques t
        where t.id = technique_positions.technique_id
          and t.status = 'published'
    )
    and exists (
        select 1
        from public.positions p
        where p.id = technique_positions.position_id
          and p.is_active = true
    )
);

drop policy if exists "Public can read active videos" on public.videos;
create policy "Public can read active videos"
on public.videos for select to anon, authenticated
using (is_active = true);

drop policy if exists "Public can read published technique videos" on public.technique_videos;
create policy "Public can read published technique videos"
on public.technique_videos for select to anon, authenticated
using (
    exists (
        select 1
        from public.techniques t
        where t.id = technique_videos.technique_id
          and t.status = 'published'
    )
    and exists (
        select 1
        from public.videos v
        where v.id = technique_videos.video_id
          and v.is_active = true
    )
);

commit;
