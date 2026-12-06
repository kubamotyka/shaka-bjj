begin;

-- Shaka BJJ
-- 005 - Seed Control area

insert into public.areas (
    name,
    slug,
    description,
    display_order,
    is_active
)
values (
    'Control',
    'control',
    'Mount, side control, knee-on-belly and other dominant pinning positions.',
    40,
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
    ('Side Control', 'side-control', 'Dominant upper-body pin with the passer positioned across the opponent''s torso.', 'both', true),
    ('Modified Side Control', 'modified-side-control', 'Side-control variation using an adjusted hip, knee or upper-body angle.', 'both', true),
    ('Twister Side Control', 'twister-side-control', 'Side-control variation with the hips facing toward the opponent''s legs.', 'both', true),
    ('Reverse Side Control', 'reverse-side-control', 'Side-control variation with the upper body oriented toward the opponent''s legs.', 'both', true),
    ('Wrestling Side Control', 'wrestling-side-control', 'Pressure-based side-control variation influenced by wrestling pinning mechanics.', 'no_gi_focused', true),
    ('Kesa Gatame', 'kesa-gatame', 'Scarf-hold control using the torso and arms to pin the opponent''s upper body.', 'both', true),
    ('Modified Kesa Gatame', 'modified-kesa-gatame', 'Modified scarf-hold control, commonly using an underhook instead of head-and-arm control.', 'both', true),
    ('Reverse Kesa Gatame', 'reverse-kesa-gatame', 'Reverse scarf-hold control with the torso facing toward the opponent''s legs.', 'both', true),
    ('North-South', 'north-south', 'Dominant pin with the athletes oriented in opposite directions and the top player controlling the upper body.', 'both', true),
    ('Knee-on-Belly', 'knee-on-belly', 'Dynamic control using one knee across the opponent''s torso while maintaining mobility.', 'both', true),
    ('Near-Side Knee-on-Belly', 'near-side-knee-on-belly', 'Knee-on-belly variation using the knee closest to the controlled side.', 'both', true),
    ('Far-Side Knee-on-Belly', 'far-side-knee-on-belly', 'Knee-on-belly variation using the knee farther from the controlled side.', 'both', true),
    ('Reverse Knee-on-Belly', 'reverse-knee-on-belly', 'Reverse-orientation knee-on-belly control.', 'both', true),
    ('Double Knee-on-Belly', 'double-knee-on-belly', 'Advanced control using both knees to restrict the opponent''s torso and hips.', 'both', true),
    ('Mount', 'mount', 'Dominant top position with the knees and hips controlling the opponent''s torso.', 'both', true),
    ('Low Mount', 'low-mount', 'Mount variation with the hips positioned low over the opponent''s hips.', 'both', true),
    ('High Mount', 'high-mount', 'Mount variation with the knees advanced toward the opponent''s shoulders.', 'both', true),
    ('Technical Mount', 'technical-mount', 'Angled mount used to control a turning opponent and expose the back.', 'both', true),
    ('S-Mount', 's-mount', 'High, angled mount with the legs forming an S-shaped configuration around the upper body.', 'both', true),
    ('Grapevine Mount', 'grapevine-mount', 'Mount variation using leg hooks to extend and control the opponent''s legs.', 'both', true),
    ('Butterfly Mount', 'butterfly-mount', 'Mount variation using butterfly-style hooks to control the opponent''s legs and hips.', 'both', true),
    ('Reverse Mount', 'reverse-mount', 'Mount variation facing toward the opponent''s legs.', 'both', true),
    ('Gift-Wrap Mount', 'gift-wrap-mount', 'Mount control trapping one of the opponent''s arms across the body.', 'both', true),
    ('Mounted Triangle Position', 'mounted-triangle-position', 'Mounted control built around a triangle configuration over the opponent''s head and arm.', 'both', true)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    applicability = excluded.applicability,
    is_active = excluded.is_active;

with mapping(slug, level, ord, parent_slug) as (
    values
        ('side-control', 'core', 10, null),
        ('modified-side-control', 'variant', 11, 'side-control'),
        ('twister-side-control', 'variant', 12, 'side-control'),
        ('reverse-side-control', 'variant', 13, 'side-control'),
        ('wrestling-side-control', 'advanced', 14, 'side-control'),
        ('kesa-gatame', 'core', 20, null),
        ('modified-kesa-gatame', 'variant', 21, 'kesa-gatame'),
        ('reverse-kesa-gatame', 'core', 22, null),
        ('north-south', 'core', 30, null),
        ('knee-on-belly', 'core', 40, null),
        ('near-side-knee-on-belly', 'variant', 41, 'knee-on-belly'),
        ('far-side-knee-on-belly', 'variant', 42, 'knee-on-belly'),
        ('reverse-knee-on-belly', 'variant', 43, 'knee-on-belly'),
        ('double-knee-on-belly', 'advanced', 44, 'knee-on-belly'),
        ('mount', 'core', 50, null),
        ('low-mount', 'core', 51, 'mount'),
        ('high-mount', 'core', 52, 'mount'),
        ('technical-mount', 'core', 53, 'mount'),
        ('s-mount', 'core', 54, 'mount'),
        ('grapevine-mount', 'variant', 55, 'mount'),
        ('butterfly-mount', 'variant', 56, 'mount'),
        ('reverse-mount', 'variant', 57, 'mount'),
        ('gift-wrap-mount', 'variant', 58, 'mount'),
        ('mounted-triangle-position', 'variant', 59, 'mount')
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
    on a.slug = 'control'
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
        ('side-control', 'Side Mount', false),
        ('kesa-gatame', 'Scarf Hold', false),
        ('modified-kesa-gatame', 'Modified Scarf Hold', false),
        ('reverse-kesa-gatame', 'Reverse Scarf Hold', false),
        ('knee-on-belly', 'Knee Mount', false),
        ('mount', 'Full Mount', false),
        ('technical-mount', 'Modified Mount', false),
        ('grapevine-mount', 'Grape Vine Mount', false)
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
