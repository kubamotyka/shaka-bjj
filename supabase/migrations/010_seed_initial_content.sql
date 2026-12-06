begin;

-- Shaka BJJ
-- 010 - Seed initial real content
--
-- Current content:
-- Closed Guard -> Armbar from Closed Guard
-- YouTube video: pQ43Oy5k9yQ
-- The whole video covers the technique, so timestamps are intentionally NULL.

-- =========================================================
-- TECHNIQUE
-- =========================================================

insert into public.techniques (
    name,
    slug,
    description,
    technique_type,
    difficulty,
    applicability,
    status
)
values (
    'Armbar from Closed Guard',
    'armbar-from-closed-guard',
    'Armbar performed from Closed Guard.',
    'submission',
    'beginner',
    'both',
    'published'
)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    technique_type = excluded.technique_type,
    difficulty = excluded.difficulty,
    applicability = excluded.applicability,
    status = excluded.status;

-- =========================================================
-- TECHNIQUE -> START POSITION
-- =========================================================

insert into public.technique_positions (
    technique_id,
    position_id,
    relation_type,
    perspective,
    is_primary,
    display_order
)
select
    t.id,
    p.id,
    'start',
    'bottom',
    true,
    10
from public.techniques t
join public.positions p
    on p.slug = 'closed-guard'
where t.slug = 'armbar-from-closed-guard'
on conflict (technique_id, position_id, relation_type) do update set
    perspective = excluded.perspective,
    is_primary = excluded.is_primary,
    display_order = excluded.display_order;

-- =========================================================
-- VIDEO
-- =========================================================

insert into public.videos (
    youtube_video_id,
    title,
    channel_name,
    language_code,
    is_active
)
values (
    'pQ43Oy5k9yQ',
    'BJJ Moves: Arm Bar From Guard by John Danaher',
    null,
    'en',
    true
)
on conflict (youtube_video_id) do update set
    title = excluded.title,
    language_code = excluded.language_code,
    is_active = excluded.is_active;

-- =========================================================
-- TECHNIQUE -> VIDEO
-- =========================================================
-- start_seconds = NULL and end_seconds = NULL are intentional.
-- They mean the entire video is relevant to this technique.

insert into public.technique_videos (
    technique_id,
    video_id,
    start_seconds,
    end_seconds,
    notes,
    display_order,
    is_primary
)
select
    t.id,
    v.id,
    null,
    null,
    null,
    10,
    true
from public.techniques t
join public.videos v
    on v.youtube_video_id = 'pQ43Oy5k9yQ'
where t.slug = 'armbar-from-closed-guard'
on conflict (technique_id, video_id)
where start_seconds is null and end_seconds is null
do update set
    display_order = excluded.display_order,
    is_primary = excluded.is_primary,
    notes = excluded.notes;

commit;
