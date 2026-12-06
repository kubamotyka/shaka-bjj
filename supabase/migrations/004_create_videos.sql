begin;

-- =========================================================
-- SHAKA BJJ
-- 004 - VIDEOS AND TECHNIQUE <-> VIDEO RELATIONSHIPS
-- =========================================================

-- =========================================================
-- VIDEOS
-- One record represents one YouTube video.
-- Timestamps do NOT belong to this table.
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

    constraint videos_youtube_video_id_not_blank
        check (char_length(trim(youtube_video_id)) > 0)
);

-- =========================================================
-- TECHNIQUE <-> VIDEO
--
-- start_seconds / end_seconds belong to the relationship,
-- because one YouTube video can contain multiple techniques.
-- NULL start/end means the whole video applies to the technique.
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
        check (
            start_seconds is null
            or start_seconds >= 0
        ),

    constraint technique_videos_end_nonnegative
        check (
            end_seconds is null
            or end_seconds >= 0
        ),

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
-- INDEXES
-- =========================================================

create index if not exists videos_active_idx
    on public.videos(is_active);

create index if not exists technique_videos_technique_idx
    on public.technique_videos(
        technique_id,
        display_order
    );

create index if not exists technique_videos_video_idx
    on public.technique_videos(video_id);

-- Prevent duplicate whole-video assignments for the same technique.
create unique index if not exists technique_videos_full_video_unique
    on public.technique_videos(
        technique_id,
        video_id
    )
    where start_seconds is null
      and end_seconds is null;

-- Prevent duplicate timestamped segments for the same technique/video.
create unique index if not exists technique_videos_segment_unique
    on public.technique_videos(
        technique_id,
        video_id,
        start_seconds,
        end_seconds
    )
    where start_seconds is not null;

-- =========================================================
-- UPDATED_AT
-- public.set_updated_at() is created by migration 001.
-- =========================================================

drop trigger if exists videos_set_updated_at
on public.videos;

create trigger videos_set_updated_at
before update on public.videos
for each row
execute function public.set_updated_at();

-- =========================================================
-- ROW LEVEL SECURITY
-- =========================================================

alter table public.videos
    enable row level security;

alter table public.technique_videos
    enable row level security;

-- =========================================================
-- PUBLIC READ GRANTS
-- =========================================================

grant select
on table
    public.videos,
    public.technique_videos
to anon, authenticated;

-- =========================================================
-- RLS POLICIES
-- =========================================================

drop policy if exists "Public can read active videos"
on public.videos;

create policy "Public can read active videos"
on public.videos
for select
to anon, authenticated
using (
    is_active = true
);


drop policy if exists "Public can read published technique videos"
on public.technique_videos;

create policy "Public can read published technique videos"
on public.technique_videos
for select
to anon, authenticated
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
