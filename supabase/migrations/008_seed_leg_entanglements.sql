begin;

-- Shaka BJJ
-- 008 - Seed Leg Entanglements area

insert into public.areas (name, slug, description, display_order, is_active)
values (
    'Leg Entanglements',
    'leg-entanglements',
    'Ashi garami, 50/50, saddle and related leg-control positions.',
    70,
    true
)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    display_order = excluded.display_order,
    is_active = excluded.is_active;

insert into public.positions (name, slug, description, applicability, is_active)
values
    ('Straight Ashi Garami', 'straight-ashi-garami', 'Foundational leg entanglement isolating one opponent leg with outside hip and leg control.', 'both', true),
    ('Butterfly Ashi', 'butterfly-ashi', 'Leg entanglement using a butterfly-style inside hook to control and elevate the opponent''s leg.', 'no_gi_focused', true),
    ('Inside Ashi Garami', 'inside-ashi-garami', 'Ashi garami variation emphasizing inside leg position around the controlled leg.', 'no_gi_focused', true),
    ('Outside Ashi Garami', 'outside-ashi-garami', 'Ashi garami variation with both controlling legs positioned to the outside of the opponent''s leg.', 'no_gi_focused', true),
    ('Reverse Ashi Garami', 'reverse-ashi-garami', 'Reverse-orientation ashi garami used for rotational control and leg attacks.', 'no_gi_focused', true),
    ('Ushiro Ashi Garami', 'ushiro-ashi-garami', 'Reverse or rear-oriented ashi configuration used to control the opponent''s leg from a different hip alignment.', 'no_gi_focused', true),
    ('Aoki Lock Position', 'aoki-lock-position', 'Advanced straight-ashi-family control associated with rotational ankle and heel exposure mechanics.', 'no_gi_focused', true),

    ('Cross Ashi Garami', 'cross-ashi-garami', 'Cross-body leg entanglement controlling the opponent''s knee line and hip rotation.', 'no_gi_focused', true),
    ('Inside Sankaku', 'inside-sankaku', 'Inside triangle leg entanglement providing strong control of the opponent''s knee line and hip.', 'no_gi_focused', true),
    ('Outside Sankaku', 'outside-sankaku', 'Triangle-style leg entanglement with an outside orientation around the controlled leg.', 'no_gi_focused', true),
    ('Reverse Saddle', 'reverse-saddle', 'Reverse-orientation saddle configuration used to maintain rotational leg control.', 'no_gi_focused', true),
    ('Backside Saddle', 'backside-saddle', 'Saddle-family position entered from behind the opponent''s hip line.', 'no_gi_focused', true),
    ('Double Trouble', 'double-trouble', 'Leg-entanglement control that captures and manages both of the opponent''s legs.', 'no_gi_focused', true),
    ('Criss-Cross Ashi', 'criss-cross-ashi', 'Advanced crossed-leg ashi configuration providing rotational control of the opponent''s legs.', 'no_gi_focused', true),
    ('Side Saddle', 'side-saddle', 'Advanced saddle-family configuration with a side-oriented hip and leg relationship.', 'no_gi_focused', true),

    ('50/50 Guard', '50-50-guard', 'Symmetrical leg entanglement in which both athletes control intertwined legs.', 'both', true),
    ('Outside 50/50', 'outside-50-50', '50/50 variation with the controlling configuration shifted toward the outside hip line.', 'no_gi_focused', true),
    ('Inside 50/50', 'inside-50-50', '50/50 variation emphasizing inside leg positioning.', 'no_gi_focused', true),
    ('Backside 50/50', 'backside-50-50', '50/50-family control reached from behind the opponent''s hip line.', 'no_gi_focused', true),
    ('Reverse 50/50', 'reverse-50-50', 'Reverse-orientation 50/50 configuration used for rotational control and attacks.', 'no_gi_focused', true),
    ('80/20 Position', '80-20-position', 'Asymmetrical 50/50-family configuration creating a stronger positional angle for one athlete.', 'no_gi_focused', true),
    ('90/10 Position', '90-10-position', 'Highly asymmetrical 50/50-family configuration prioritizing dominant hip and knee-line control.', 'no_gi_focused', true),
    ('Bear Trap', 'bear-trap', 'Advanced leg-entanglement configuration controlling the opponent''s legs during rotational exchanges.', 'no_gi_focused', true),

    ('K Guard', 'k-guard', 'Open guard used for sweeps and entries into leg entanglements.', 'both', true),
    ('False Reap Position', 'false-reap-position', 'Leg-control position creating rotational access to backside and cross-ashi-family entanglements.', 'no_gi_focused', true),
    ('Single-Leg X Guard', 'single-leg-x-guard', 'Single-leg guard and ashi-family control used for sweeps and leg attacks.', 'both', true),
    ('X Guard', 'x-guard', 'Open guard controlling the opponent underneath the base and providing entries to leg entanglements.', 'both', true),
    ('Reverse X Guard', 'reverse-x-guard', 'Reverse X Guard configuration used to off-balance and enter rotational leg controls.', 'both', true),
    ('Backside Leg Entanglement', 'backside-leg-entanglement', 'General backside leg-control position established behind the opponent''s hip or knee line.', 'no_gi_focused', true),
    ('Leg-Lace Position', 'leg-lace-position', 'Leg-control configuration connecting or crossing the opponent''s legs to limit movement.', 'both', true),
    ('Truck Position', 'truck-position', 'Lower-body control position using leg entanglement and hip control to expose the back or attack the legs.', 'both', true)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    applicability = excluded.applicability,
    is_active = excluded.is_active;

with mapping(slug, level, ord, parent_slug) as (
    values
        ('straight-ashi-garami', 'core', 10, null),
        ('butterfly-ashi', 'core', 11, 'straight-ashi-garami'),
        ('inside-ashi-garami', 'variant', 12, 'straight-ashi-garami'),
        ('outside-ashi-garami', 'core', 13, 'straight-ashi-garami'),
        ('reverse-ashi-garami', 'variant', 14, 'straight-ashi-garami'),
        ('ushiro-ashi-garami', 'variant', 15, 'straight-ashi-garami'),
        ('aoki-lock-position', 'advanced', 16, 'straight-ashi-garami'),

        ('cross-ashi-garami', 'core', 20, null),
        ('inside-sankaku', 'core', 21, 'cross-ashi-garami'),
        ('outside-sankaku', 'variant', 22, 'cross-ashi-garami'),
        ('reverse-saddle', 'variant', 23, 'inside-sankaku'),
        ('backside-saddle', 'variant', 24, 'inside-sankaku'),
        ('double-trouble', 'variant', 25, 'inside-sankaku'),
        ('criss-cross-ashi', 'advanced', 26, 'cross-ashi-garami'),
        ('side-saddle', 'advanced', 27, 'inside-sankaku'),

        ('50-50-guard', 'core', 30, null),
        ('outside-50-50', 'variant', 31, '50-50-guard'),
        ('inside-50-50', 'variant', 32, '50-50-guard'),
        ('backside-50-50', 'variant', 33, '50-50-guard'),
        ('reverse-50-50', 'variant', 34, '50-50-guard'),
        ('80-20-position', 'variant', 35, '50-50-guard'),
        ('90-10-position', 'variant', 36, '50-50-guard'),
        ('bear-trap', 'advanced', 37, '50-50-guard'),

        ('k-guard', 'core', 40, null),
        ('false-reap-position', 'variant', 41, 'k-guard'),
        ('single-leg-x-guard', 'core', 50, null),
        ('x-guard', 'variant', 51, null),
        ('reverse-x-guard', 'variant', 52, 'x-guard'),
        ('backside-leg-entanglement', 'advanced', 60, null),
        ('leg-lace-position', 'advanced', 61, null),
        ('truck-position', 'advanced', 62, null)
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
    case
        when exists (
            select 1
            from public.position_areas existing
            where existing.position_id = p.id
              and existing.is_primary = true
        ) then false
        else true
    end,
    true
from mapping
join public.positions p
    on p.slug = mapping.slug
join public.areas a
    on a.slug = 'leg-entanglements'
left join public.positions parent
    on parent.slug = mapping.parent_slug
on conflict (position_id, area_id) do update set
    parent_position_id = excluded.parent_position_id,
    display_level = excluded.display_level,
    display_order = excluded.display_order,
    is_selectable = excluded.is_selectable;

with alias_data(slug, alias, abbreviation) as (
    values
        ('straight-ashi-garami', 'Standard Ashi', false),
        ('straight-ashi-garami', 'SLX', true),
        ('straight-ashi-garami', 'Single-Leg X', false),
        ('inside-sankaku', 'Saddle', false),
        ('inside-sankaku', '411', true),
        ('inside-sankaku', 'Honey Hole', false),
        ('double-trouble', 'Double-Leg Control', false),
        ('50-50-guard', 'Fifty-Fifty', false),
        ('80-20-position', 'Eighty-Twenty', false),
        ('90-10-position', 'Ninety-Ten', false)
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
