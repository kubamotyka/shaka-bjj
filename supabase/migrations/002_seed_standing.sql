begin;

-- Shaka BJJ
-- 002 - Seed Standing area
-- Recreates the currently confirmed Standing taxonomy: 19 positions.

insert into public.areas (
    name,
    slug,
    description,
    display_order,
    is_active
)
values (
    'Standing',
    'standing',
    'Takedowns, clinch positions and standing controls.',
    10,
    true
)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    display_order = excluded.display_order,
    is_active = excluded.is_active;

insert into public.positions (
    name,
    slug,
    description,
    applicability,
    is_active
)
values
    ('Neutral Standing', 'neutral-standing', 'Neutral standing position before dominant grips or controls are established.', 'both', true),
    ('Standing Clinch', 'standing-clinch', 'General standing clinch position with upper-body connection.', 'both', true),
    ('Collar Tie', 'collar-tie', 'Standing control around the opponent''s head or neck.', 'no_gi_focused', true),
    ('Double Collar Tie', 'double-collar-tie', 'Standing clinch using two collar ties.', 'no_gi_focused', true),
    ('Underhook Clinch', 'underhook-clinch', 'Standing clinch with an established underhook.', 'both', true),
    ('Double Underhooks', 'double-underhooks', 'Standing clinch with underhooks established on both sides.', 'both', true),
    ('Overhook Clinch', 'overhook-clinch', 'Standing clinch based around an overhook or whizzer.', 'both', true),
    ('Over-Under Clinch', 'over-under-clinch', 'Standing clinch with one underhook and one overhook.', 'both', true),
    ('Body Lock', 'body-lock', 'Standing upper-body control with the arms connected around the opponent''s torso.', 'both', true),
    ('Rear Body Lock', 'rear-body-lock', 'Body-lock control established from behind the opponent.', 'both', true),
    ('Russian Tie', 'russian-tie', 'Two-on-one standing arm control used for off-balancing and positional entries.', 'both', true),
    ('Standing Front Headlock', 'standing-front-headlock', 'Front headlock control maintained while both athletes remain standing.', 'both', true),
    ('Single-Leg Control', 'single-leg-control', 'Standing position where one of the opponent''s legs has been isolated and controlled.', 'both', true),
    ('High Crotch Control', 'high-crotch-control', 'Standing leg-control position with deep control of the opponent''s upper leg.', 'both', true),
    ('Arm Drag Position', 'arm-drag-position', 'Standing transitional control created after clearing the opponent''s arm across the body.', 'both', true),
    ('Standing Back Control', 'standing-back-control', 'Back control maintained while both athletes remain standing.', 'both', true),
    ('Collar-and-Sleeve Standing', 'collar-and-sleeve-standing', 'Standing gi control using a collar grip and a sleeve grip.', 'gi_only', true),
    ('Georgian Grip', 'georgian-grip', 'Standing gi control using a deep grip over the opponent''s back or belt line.', 'gi_only', true),
    ('Russian Belt Grip', 'russian-belt-grip', 'Standing gi control using a deep belt or back grip.', 'gi_only', true)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    applicability = excluded.applicability,
    is_active = excluded.is_active;

with mapping(slug, level, ord, parent_slug) as (
    values
        ('neutral-standing', 'core', 10, null),
        ('standing-clinch', 'core', 20, null),
        ('collar-tie', 'core', 21, 'standing-clinch'),
        ('double-collar-tie', 'variant', 22, 'collar-tie'),
        ('underhook-clinch', 'core', 23, 'standing-clinch'),
        ('double-underhooks', 'variant', 24, 'underhook-clinch'),
        ('overhook-clinch', 'variant', 25, 'standing-clinch'),
        ('over-under-clinch', 'core', 26, 'standing-clinch'),
        ('body-lock', 'core', 27, 'standing-clinch'),
        ('rear-body-lock', 'variant', 28, 'body-lock'),
        ('russian-tie', 'core', 29, 'standing-clinch'),
        ('standing-front-headlock', 'core', 30, 'standing-clinch'),
        ('single-leg-control', 'core', 40, 'neutral-standing'),
        ('high-crotch-control', 'variant', 41, 'single-leg-control'),
        ('arm-drag-position', 'variant', 50, 'standing-clinch'),
        ('standing-back-control', 'variant', 51, 'standing-clinch'),
        ('collar-and-sleeve-standing', 'variant', 60, 'standing-clinch'),
        ('georgian-grip', 'advanced', 70, 'standing-clinch'),
        ('russian-belt-grip', 'advanced', 71, 'standing-clinch')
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
join public.positions p
    on p.slug = mapping.slug
join public.areas a
    on a.slug = 'standing'
left join public.positions parent
    on parent.slug = mapping.parent_slug
on conflict (position_id, area_id) do update set
    parent_position_id = excluded.parent_position_id,
    display_level = excluded.display_level,
    display_order = excluded.display_order,
    is_primary = excluded.is_primary,
    is_selectable = excluded.is_selectable;

with alias_data(slug, alias, abbreviation) as (
    values
        ('russian-tie', 'Two-on-One', false),
        ('double-collar-tie', 'Thai Clinch', false),
        ('overhook-clinch', 'Whizzer Clinch', false)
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

commit;
