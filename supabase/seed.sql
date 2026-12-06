begin;

-- =========================================================
-- SHAKA BJJ
-- SEED - CURRENT CONFIRMED DATA
-- =========================================================

-- This seed is idempotent and recreates the currently confirmed data:
-- 8 areas, 19 Standing mappings, 47 Guard mappings,
-- confirmed position aliases, and the first technique/video flow.

-- =========================================================
-- AREAS
-- =========================================================

insert into public.areas (
    name,
    slug,
    description,
    display_order,
    is_active
)
values
    ('Standing', 'standing', 'Takedowns, clinch positions and standing controls.', 10, true),
    ('Guard', 'guard', 'Closed, open, half and other guard positions.', 20, true),
    ('Guard Passing', 'guard-passing', 'Top positions used to control and pass the guard.', 30, true),
    ('Control', 'control', 'Mount, side control, knee-on-belly and other pins.', 40, true),
    ('Back Control', 'back-control', 'Positions used to control and attack from the back.', 50, true),
    ('Turtle', 'turtle', 'Turtle positions, rides and related controls.', 60, true),
    ('Leg Entanglements', 'leg-entanglements', 'Ashi garami, 50/50, saddle and related positions.', 70, true),
    ('Submission Control', 'submission-control', 'Positions focused on controlling submission setups.', 80, true)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    display_order = excluded.display_order,
    is_active = excluded.is_active;

-- Canonical positions used by current Standing + Guard taxonomy
insert into public.positions (name, slug, description, applicability, is_active)
values
  ('Neutral Standing','neutral-standing','Neutral standing position before dominant grips or controls are established.','both',true),
  ('Standing Clinch','standing-clinch','General standing clinch position with upper-body connection.','both',true),
  ('Collar Tie','collar-tie','Standing control around the opponent''s head or neck.','no_gi_focused',true),
  ('Double Collar Tie','double-collar-tie','Standing clinch using two collar ties.','no_gi_focused',true),
  ('Underhook Clinch','underhook-clinch','Standing clinch with an established underhook.','both',true),
  ('Double Underhooks','double-underhooks','Standing clinch with underhooks established on both sides.','both',true),
  ('Overhook Clinch','overhook-clinch','Standing clinch based around an overhook or whizzer.','both',true),
  ('Over-Under Clinch','over-under-clinch','Standing clinch with one underhook and one overhook.','both',true),
  ('Body Lock','body-lock','Standing upper-body control with the arms connected around the torso.','both',true),
  ('Rear Body Lock','rear-body-lock','Body-lock control established from behind the opponent.','both',true),
  ('Russian Tie','russian-tie','Two-on-one standing arm control.','both',true),
  ('Standing Front Headlock','standing-front-headlock','Front headlock control while both athletes remain standing.','both',true),
  ('Single-Leg Control','single-leg-control','Standing position controlling one of the opponent''s legs.','both',true),
  ('High Crotch Control','high-crotch-control','Standing leg-control position with deep upper-leg control.','both',true),
  ('Arm Drag Position','arm-drag-position','Standing transitional control after clearing the opponent''s arm across the body.','both',true),
  ('Standing Back Control','standing-back-control','Back control while both athletes remain standing.','both',true),
  ('Collar-and-Sleeve Standing','collar-and-sleeve-standing','Standing gi control using a collar grip and sleeve grip.','gi_only',true),
  ('Georgian Grip','georgian-grip','Standing gi control using a deep grip over the back or belt line.','gi_only',true),
  ('Russian Belt Grip','russian-belt-grip','Standing gi control using a deep belt or back grip.','gi_only',true),

  ('Closed Guard','closed-guard','Control using both legs closed around the opponent.','both',true),
  ('Half Guard','half-guard','Guard controlling one of the opponent''s legs.','both',true),
  ('Knee Shield Half Guard','knee-shield-half-guard','Half guard variation using the upper leg as a frame.','both',true),
  ('High Knee Shield','high-knee-shield','Knee shield with the shielding knee positioned high across the torso.','both',true),
  ('Low Knee Shield','low-knee-shield','Knee shield with a lower frame across the opponent''s body.','both',true),
  ('Lockdown','lockdown','Half guard variation entangling the opponent''s trapped leg.','both',true),
  ('Half Butterfly Guard','half-butterfly-guard','Hybrid position combining half guard with a butterfly hook.','both',true),
  ('Deep Half Guard','deep-half-guard','Half guard played underneath the opponent''s center of gravity.','both',true),
  ('Reverse Half Guard','reverse-half-guard','Half guard with reversed orientation relative to standard half guard.','both',true),
  ('Octopus Half Guard','octopus-half-guard','Half guard using around-the-back upper-body control.','both',true),
  ('Dogfight','dogfight','Kneeling half-guard battle commonly reached after obtaining an underhook.','both',true),
  ('Coyote Half Guard','coyote-half-guard','Offensive underhook half-guard variation focused on coming up to the knees.','both',true),
  ('Waiter Guard','waiter-guard','Underneath half-guard configuration controlling the opponent''s leg.','both',true),
  ('Three-Quarter Guard','three-quarter-guard','Guard retaining a partial entanglement around one opponent leg.','both',true),
  ('Quarter Guard','quarter-guard','Guard controlling the lower portion of one opponent leg.','both',true),
  ('Butterfly Guard','butterfly-guard','Open guard using butterfly hooks to control and elevate the opponent.','both',true),
  ('Seated Open Guard','seated-open-guard','Open guard played primarily from a seated position.','both',true),
  ('Single Butterfly Hook','single-butterfly-hook','Butterfly configuration using one primary butterfly hook.','both',true),
  ('Shin-to-Shin Guard','shin-to-shin-guard','Seated guard using shin-to-shin leg connection.','both',true),
  ('Sit-Up Guard','sit-up-guard','Seated guard controlling a standing opponent from an upright posture.','both',true),
  ('Koala Guard','koala-guard','Seated guard attaching closely to one of the opponent''s legs.','both',true),
  ('Wrestle-Up Position','wrestle-up-position','Guard position used to transition toward standing or wrestling control.','both',true),
  ('Supine Open Guard','supine-open-guard','Open guard played primarily from the back.','both',true),
  ('Feet-on-Hips Guard','feet-on-hips-guard','Open guard using the feet on the opponent''s hips to manage distance.','both',true),
  ('Collar-and-Sleeve Guard','collar-and-sleeve-guard','Gi open guard based on simultaneous collar and sleeve control.','gi_only',true),
  ('Spider Guard','spider-guard','Gi open guard using sleeve grips and foot control on the arms.','gi_only',true),
  ('Lasso Guard','lasso-guard','Gi open guard using a leg wrapped around a controlled arm.','gi_only',true),
  ('Double-Sleeve Guard','double-sleeve-guard','Gi open guard controlling both sleeves.','gi_only',true),
  ('De La Riva Guard','de-la-riva-guard','Open guard structured around an outside leg hook.','both',true),
  ('Deep De La Riva','deep-de-la-riva','De La Riva variation with a deeper hook and rotational control.','both',true),
  ('De La Riva X','de-la-riva-x','De La Riva variation transitioning toward X Guard control.','both',true),
  ('Reverse De La Riva Guard','reverse-de-la-riva-guard','Open guard using an inside hook against the opponent''s leg.','both',true),
  ('X Guard','x-guard','Open guard controlling the opponent underneath the base.','both',true),
  ('Reverse X Guard','reverse-x-guard','X Guard variation with a reversed leg configuration.','both',true),
  ('Single-Leg X Guard','single-leg-x-guard','Single-leg guard used for sweeps and entries into leg entanglements.','both',true),
  ('K Guard','k-guard','Open guard used for sweeps and entries into leg entanglements.','both',true),
  ('Reverse K Guard','reverse-k-guard','Inverted K Guard variation used to access leg entanglements.','no_gi_focused',true),
  ('Matrix Position','matrix-position','Advanced leg-control position commonly used for back takes.','gi_focused',true),
  ('False Reap Position','false-reap-position','Leg-control configuration used to enter rotational leg entanglements.','no_gi_focused',true),
  ('Lapel Guard','lapel-guard','Family of gi guards using the opponent''s lapel as additional control.','gi_only',true),
  ('Worm Guard','worm-guard','Lapel guard using the opponent''s lapel wrapped around the leg.','gi_only',true),
  ('Squid Guard','squid-guard','Advanced lapel guard using lapel control around the legs and hips.','gi_only',true),
  ('Lapel Lasso Guard','lapel-lasso-guard','Lasso-style guard incorporating the opponent''s lapel.','gi_only',true),
  ('Inverted Guard','inverted-guard','Open guard played from an inverted orientation.','both',true),
  ('Tornado Guard','tornado-guard','Inverted guard used to create rotational sweeps and transitions.','both',true),
  ('Rubber Guard','rubber-guard','Closed-guard family using high leg and posture control.','no_gi_focused',true),
  ('Williams Guard','williams-guard','Closed-guard variation using shoulder and upper-body control.','both',true)
on conflict (slug) do update set
  name = excluded.name,
  description = excluded.description,
  applicability = excluded.applicability,
  is_active = excluded.is_active;


-- Helper mapping data: exact current state confirmed from Supabase.
with mapping(area_slug, slug, level, ord, parent_slug) as (
  values
    ('standing','neutral-standing','core',10,null),
    ('standing','standing-clinch','core',20,null),
    ('standing','collar-tie','core',21,'standing-clinch'),
    ('standing','double-collar-tie','variant',22,'collar-tie'),
    ('standing','underhook-clinch','core',23,'standing-clinch'),
    ('standing','double-underhooks','variant',24,'underhook-clinch'),
    ('standing','overhook-clinch','variant',25,'standing-clinch'),
    ('standing','over-under-clinch','core',26,'standing-clinch'),
    ('standing','body-lock','core',27,'standing-clinch'),
    ('standing','rear-body-lock','variant',28,'body-lock'),
    ('standing','russian-tie','core',29,'standing-clinch'),
    ('standing','standing-front-headlock','core',30,'standing-clinch'),
    ('standing','single-leg-control','core',40,'neutral-standing'),
    ('standing','high-crotch-control','variant',41,'single-leg-control'),
    ('standing','arm-drag-position','variant',50,'standing-clinch'),
    ('standing','standing-back-control','variant',51,'standing-clinch'),
    ('standing','collar-and-sleeve-standing','variant',60,'standing-clinch'),
    ('standing','georgian-grip','advanced',70,'standing-clinch'),
    ('standing','russian-belt-grip','advanced',71,'standing-clinch'),

    ('guard','closed-guard','core',10,null),
    ('guard','half-guard','core',20,null),
    ('guard','knee-shield-half-guard','variant',21,'half-guard'),
    ('guard','high-knee-shield','variant',22,'knee-shield-half-guard'),
    ('guard','low-knee-shield','variant',23,'knee-shield-half-guard'),
    ('guard','lockdown','variant',24,'half-guard'),
    ('guard','half-butterfly-guard','variant',25,'half-guard'),
    ('guard','deep-half-guard','core',26,'half-guard'),
    ('guard','reverse-half-guard','variant',27,'half-guard'),
    ('guard','octopus-half-guard','variant',28,'half-guard'),
    ('guard','dogfight','core',29,'half-guard'),
    ('guard','butterfly-guard','core',30,null),
    ('guard','coyote-half-guard','variant',30,'half-guard'),
    ('guard','waiter-guard','variant',31,'half-guard'),
    ('guard','three-quarter-guard','variant',32,'half-guard'),
    ('guard','quarter-guard','core',33,'half-guard'),
    ('guard','seated-open-guard','core',40,null),
    ('guard','single-butterfly-hook','variant',41,'butterfly-guard'),
    ('guard','shin-to-shin-guard','core',42,'seated-open-guard'),
    ('guard','sit-up-guard','core',43,'seated-open-guard'),
    ('guard','koala-guard','variant',44,'seated-open-guard'),
    ('guard','wrestle-up-position','core',45,'seated-open-guard'),
    ('guard','supine-open-guard','core',50,null),
    ('guard','feet-on-hips-guard','core',51,'supine-open-guard'),
    ('guard','collar-and-sleeve-guard','core',52,'supine-open-guard'),
    ('guard','spider-guard','core',53,'supine-open-guard'),
    ('guard','lasso-guard','core',54,'supine-open-guard'),
    ('guard','double-sleeve-guard','variant',55,'supine-open-guard'),
    ('guard','de-la-riva-guard','core',60,null),
    ('guard','deep-de-la-riva','variant',61,'de-la-riva-guard'),
    ('guard','de-la-riva-x','variant',62,'de-la-riva-guard'),
    ('guard','reverse-de-la-riva-guard','core',70,null),
    ('guard','x-guard','core',80,null),
    ('guard','reverse-x-guard','variant',81,'x-guard'),
    ('guard','single-leg-x-guard','core',90,null),
    ('guard','k-guard','core',100,null),
    ('guard','reverse-k-guard','variant',101,'k-guard'),
    ('guard','matrix-position','advanced',102,'de-la-riva-guard'),
    ('guard','false-reap-position','advanced',103,'k-guard'),
    ('guard','lapel-guard','core',110,'supine-open-guard'),
    ('guard','worm-guard','variant',111,'lapel-guard'),
    ('guard','squid-guard','variant',112,'lapel-guard'),
    ('guard','lapel-lasso-guard','variant',113,'lapel-guard'),
    ('guard','inverted-guard','core',120,'supine-open-guard'),
    ('guard','tornado-guard','advanced',121,'inverted-guard'),
    ('guard','rubber-guard','variant',130,'closed-guard'),
    ('guard','williams-guard','variant',131,'closed-guard')
)
insert into public.position_areas (
  position_id,
  area_id,
  parent_position_id,
  display_level,
  display_order,
  is_primary,
  is_selectable
)
select
  p.id,
  a.id,
  parent.id,
  mapping.level,
  mapping.ord,
  true,
  true
from mapping
join public.positions p on p.slug = mapping.slug
join public.areas a on a.slug = mapping.area_slug
left join public.positions parent on parent.slug = mapping.parent_slug
on conflict (position_id, area_id) do update set
  parent_position_id = excluded.parent_position_id,
  display_level = excluded.display_level,
  display_order = excluded.display_order,
  is_primary = excluded.is_primary,
  is_selectable = excluded.is_selectable;

-- =========================================================
-- POSITION ALIASES
-- Confirmed aliases already present in the current database.
-- =========================================================

with alias_data(slug, alias, abbreviation) as (
    values
        ('russian-tie', 'Two-on-One', false),
        ('double-collar-tie', 'Thai Clinch', false),
        ('overhook-clinch', 'Whizzer Clinch', false),
        ('knee-shield-half-guard', 'Z Guard', false),
        ('three-quarter-guard', '3/4 Guard', true),
        ('quarter-guard', '1/4 Guard', true),
        ('de-la-riva-guard', 'DLR', true),
        ('reverse-de-la-riva-guard', 'RDLR', true),
        ('single-leg-x-guard', 'SLX', true),
        ('single-leg-x-guard', 'Straight Ashi Garami', false),
        ('collar-and-sleeve-guard', 'Collar Sleeve Guard', false)
)
insert into public.position_aliases (
    position_id,
    alias,
    language_code,
    is_abbreviation
)
select
    p.id,
    alias_data.alias,
    'en',
    alias_data.abbreviation
from alias_data
join public.positions p
    on p.slug = alias_data.slug
on conflict (alias, language_code) do update set
    position_id = excluded.position_id,
    is_abbreviation = excluded.is_abbreviation;

-- =========================================================
-- FIRST PUBLISHED TECHNIQUE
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
-- FIRST YOUTUBE VIDEO
-- The whole video covers the technique, so both timestamps are NULL.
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
  and not exists (
      select 1
      from public.technique_videos tv
      where tv.technique_id = t.id
        and tv.video_id = v.id
        and tv.start_seconds is null
        and tv.end_seconds is null
  );

commit;
