begin;

-- Shaka BJJ
-- 004 - Seed Guard Passing area

insert into public.areas (name, slug, description, display_order, is_active)
values (
    'Guard Passing',
    'guard-passing',
    'Top positions used to control and pass the guard.',
    30,
    true
)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    display_order = excluded.display_order,
    is_active = excluded.is_active;

insert into public.positions (name, slug, description, applicability, is_active)
values
    ('Standing Open Guard Top', 'standing-open-guard-top', 'Top position against an opponent playing open guard while the passer remains standing.', 'both', true),
    ('Kneeling Open Guard Top', 'kneeling-open-guard-top', 'Top position against open guard while the passer remains primarily on the knees.', 'both', true),
    ('Combat Base Top', 'combat-base-top', 'Asymmetrical kneeling top position used to manage distance and begin guard passing.', 'both', true),
    ('Headquarters Position', 'headquarters-position', 'Top passing position controlling one of the guard player''s legs between the passer''s legs.', 'both', true),
    ('Half Guard Top', 'half-guard-top', 'Top position while one leg remains trapped in the opponent''s half guard.', 'both', true),
    ('Leg-Drag Position', 'leg-drag-position', 'Top control with both opponent legs displaced to one side to expose the hips and back.', 'both', true),
    ('Body-Lock Passing Position', 'body-lock-passing-position', 'Top passing control built around a body lock that restricts hip movement.', 'no_gi_focused', true),
    ('Stack Position', 'stack-position', 'Top passing control compressing the opponent''s hips toward the upper body.', 'both', true),
    ('Knee-Staple Position', 'knee-staple-position', 'Passing control pinning an opponent leg to limit guard recovery.', 'both', true),
    ('Double-Under Control', 'double-under-control', 'Passing control with both arms underneath the opponent''s legs.', 'both', true),
    ('Over-Under Passing Position', 'over-under-passing-position', 'Passing control using one arm under a leg and the other over the opposite leg.', 'both', true),
    ('Chest-to-Chest Half Guard Top', 'chest-to-chest-half-guard-top', 'Half guard top configuration using chest-to-chest upper-body control.', 'both', true),
    ('Hip-Switch Half Guard Top', 'hip-switch-half-guard-top', 'Half guard top configuration using a hip switch to control the trapped leg and upper body.', 'both', true),
    ('Reverse Half Guard Top', 'reverse-half-guard-top', 'Top half-guard configuration with the passer facing toward the opponent''s legs.', 'both', true),
    ('Float Passing Position', 'float-passing-position', 'Mobile top passing position using weight transfer and leg pummeling rather than a fixed pin.', 'no_gi_focused', true),
    ('North-South Passing Position', 'north-south-passing-position', 'Advanced passing control with the passer moving around the opponent''s head toward north-south.', 'both', true)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    applicability = excluded.applicability,
    is_active = excluded.is_active;

with mapping(slug, level, ord, parent_slug) as (
    values
        ('standing-open-guard-top', 'core', 10, null),
        ('headquarters-position', 'core', 11, 'standing-open-guard-top'),
        ('leg-drag-position', 'core', 12, 'standing-open-guard-top'),
        ('body-lock-passing-position', 'core', 13, 'standing-open-guard-top'),
        ('stack-position', 'core', 14, 'standing-open-guard-top'),
        ('float-passing-position', 'variant', 15, 'standing-open-guard-top'),
        ('kneeling-open-guard-top', 'core', 20, null),
        ('combat-base-top', 'core', 21, 'kneeling-open-guard-top'),
        ('knee-staple-position', 'variant', 22, 'kneeling-open-guard-top'),
        ('double-under-control', 'variant', 23, 'kneeling-open-guard-top'),
        ('over-under-passing-position', 'variant', 24, 'kneeling-open-guard-top'),
        ('half-guard-top', 'core', 30, null),
        ('chest-to-chest-half-guard-top', 'variant', 31, 'half-guard-top'),
        ('hip-switch-half-guard-top', 'variant', 32, 'half-guard-top'),
        ('reverse-half-guard-top', 'variant', 33, 'half-guard-top'),
        ('north-south-passing-position', 'advanced', 40, null)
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
join public.areas a on a.slug = 'guard-passing'
left join public.positions parent on parent.slug = mapping.parent_slug
on conflict (position_id, area_id) do update set
    parent_position_id = excluded.parent_position_id,
    display_level = excluded.display_level,
    display_order = excluded.display_order,
    is_primary = excluded.is_primary,
    is_selectable = excluded.is_selectable;

with alias_data(slug, alias, abbreviation) as (
    values
        ('headquarters-position', 'HQ Position', true),
        ('body-lock-passing-position', 'Body Lock Passing Position', false),
        ('double-under-control', 'Double Unders', false),
        ('leg-drag-position', 'Leg Drag', false)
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
join public.positions p on p.slug = alias_data.slug
on conflict (alias, language_code) do update set
    position_id = excluded.position_id,
    is_abbreviation = excluded.is_abbreviation;

commit;
