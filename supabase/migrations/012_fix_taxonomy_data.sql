begin;

-- Shaka BJJ
-- 012 - Taxonomy data fixes
--
-- 1. Back Control: the hook-count variants (two hooks, one hook, without
--    hooks, body triangle) were nested under "Seated Back Control". They
--    apply to Back Control in general, so they move up one level.
-- 2. The alias "Back Mount" belongs to "Back Control", not to its
--    "two hooks" variant.
-- 3. The alias "Straight Ashi Garami" was attached to "Single-Leg X Guard",
--    but Straight Ashi Garami is a position of its own, so searches matched
--    two different things. The alias is removed.
-- 4. A position now has exactly one primary area (enforced by an index):
--      - Standing Back Control  -> primary: Back Control (secondary: Standing)
--      - Standing Front Headlock -> primary: Turtle      (secondary: Standing)
--    To flip a choice later, update position_areas.is_primary for the
--    two rows of that position (demote one before promoting the other).
--
-- Safe to run more than once. Every step looks positions up by slug and does
-- nothing when the expected rows are not found.

-- =========================================================
-- 1. BACK CONTROL HIERARCHY
-- =========================================================

update public.position_areas pa
set parent_position_id = parent.id
from public.areas a,
     public.positions child,
     public.positions parent,
     public.positions seated
where a.slug = 'back-control'
  and pa.area_id = a.id
  and pa.position_id = child.id
  and child.slug in (
      'back-control-two-hooks',
      'back-control-one-hook',
      'body-triangle-back-control',
      'back-control-without-hooks'
  )
  and parent.slug = 'back-control'
  and seated.slug = 'seated-back-control'
  and pa.parent_position_id = seated.id;

-- =========================================================
-- 2. ALIAS "BACK MOUNT"
-- =========================================================

update public.position_aliases al
set position_id = target.id
from public.positions source,
     public.positions target
where al.alias = 'Back Mount'
  and al.position_id = source.id
  and source.slug = 'back-control-two-hooks'
  and target.slug = 'back-control';

-- =========================================================
-- 3. ALIAS "STRAIGHT ASHI GARAMI"
-- Removed only when the real position exists.
-- =========================================================

delete from public.position_aliases al
using public.positions holder,
      public.positions real_position
where al.position_id = holder.id
  and holder.slug = 'single-leg-x-guard'
  and al.alias = 'Straight Ashi Garami'
  and real_position.slug = 'straight-ashi-garami';

-- =========================================================
-- 4. ONE PRIMARY AREA PER POSITION
-- =========================================================

-- Known cases: demote the Standing row once the other area is primary.
update public.position_areas pa
set is_primary = false
from public.positions p,
     public.areas standing
where pa.position_id = p.id
  and pa.area_id = standing.id
  and standing.slug = 'standing'
  and pa.is_primary
  and (
      (
          p.slug = 'standing-back-control'
          and exists (
              select 1
              from public.position_areas other
              join public.areas other_area on other_area.id = other.area_id
              where other.position_id = p.id
                and other_area.slug = 'back-control'
                and other.is_primary
          )
      )
      or (
          p.slug = 'standing-front-headlock'
          and exists (
              select 1
              from public.position_areas other
              join public.areas other_area on other_area.id = other.area_id
              where other.position_id = p.id
                and other_area.slug = 'turtle'
                and other.is_primary
          )
      )
  );

-- Safety net for anything else (for example rows added by hand):
-- keep the primary row of the earliest area, demote the rest.
with ranked as (
    select
        pa.position_id,
        pa.area_id,
        row_number() over (
            partition by pa.position_id
            order by a.display_order, a.slug
        ) as rn
    from public.position_areas pa
    join public.areas a on a.id = pa.area_id
    where pa.is_primary
)
update public.position_areas pa
set is_primary = false
from ranked r
where pa.position_id = r.position_id
  and pa.area_id = r.area_id
  and r.rn > 1;

create unique index if not exists position_areas_one_primary_idx
    on public.position_areas(position_id)
    where is_primary;

commit;
