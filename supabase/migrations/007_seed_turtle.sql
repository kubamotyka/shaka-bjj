begin;

-- Shaka BJJ
-- 007 - Seed Turtle area

insert into public.areas (
    name,
    slug,
    description,
    display_order,
    is_active
)
values (
    'Turtle',
    'turtle',
    'Turtle positions, rides, front-headlock controls and related top/bottom configurations.',
    60,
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
    ('Turtle', 'turtle', 'Base turtle position with the bottom athlete protecting the torso and limbs while remaining on knees and elbows or hands.', 'both', true),
    ('Compact Turtle', 'compact-turtle', 'Defensive turtle variation with elbows and knees kept close to reduce openings.', 'both', true),
    ('Open Turtle', 'open-turtle', 'Turtle variation in which the defensive structure is more extended and creates larger transitional openings.', 'both', true),
    ('Seated Turtle', 'seated-turtle', 'Turtle-related defensive position with the hips closer to the mat and posture partially seated.', 'both', true),
    ('Standing Turtle', 'standing-turtle', 'Turtle-related defensive position while rising toward the feet.', 'both', true),
    ('Referee''s Position', 'referees-position', 'All-fours position commonly associated with wrestling-style starts and breakdowns.', 'no_gi_focused', true),
    ('Side Turtle Control', 'side-turtle-control', 'Top control maintained from the side of an opponent in turtle.', 'both', true),
    ('Rear Turtle Control', 'rear-turtle-control', 'Top control maintained directly behind an opponent in turtle.', 'both', true),
    ('Spiral Ride', 'spiral-ride', 'Wrestling-influenced ride using upper-body and hip control to break down or turn a turtled opponent.', 'no_gi_focused', true),
    ('Tight-Waist Control', 'tight-waist-control', 'Top ride using a tight waist connection to control the opponent''s hips and posture.', 'no_gi_focused', true),
    ('Claw Ride', 'claw-ride', 'Ride using upper-body claw-style control to maintain connection and expose the opponent''s back.', 'no_gi_focused', true),
    ('Breakdown Position', 'breakdown-position', 'Top turtle-control position focused on collapsing the opponent''s base before advancing.', 'both', true),
    ('Front Headlock', 'front-headlock', 'Control of the opponent''s head and arm from the front while the opponent is bent forward or on the knees.', 'both', true),
    ('Standing Front Headlock', 'standing-front-headlock', 'Front headlock control maintained while both athletes remain standing.', 'both', true),
    ('Kneeling Front Headlock', 'kneeling-front-headlock', 'Front headlock control with one or both athletes primarily on the knees.', 'both', true),
    ('Sprawl Front Headlock', 'sprawl-front-headlock', 'Front headlock combined with a sprawl to control the opponent''s head, shoulders and forward movement.', 'both', true),
    ('Arm-In Front Headlock', 'arm-in-front-headlock', 'Front headlock configuration that encloses one of the opponent''s arms.', 'both', true),
    ('Chin-Strap Front Headlock', 'chin-strap-front-headlock', 'Front headlock configuration using chin-strap control to manage posture and rotation.', 'no_gi_focused', true),
    ('Guillotine Control', 'guillotine-control', 'Front-headlock control configured around a guillotine-style neck connection before the submission finish.', 'both', true),
    ('D''Arce Control', 'darce-control', 'Head-and-arm control configuration used to stabilize a D''Arce attack before finishing.', 'no_gi_focused', true),
    ('Anaconda Control', 'anaconda-control', 'Head-and-arm control configuration used to stabilize an Anaconda attack before finishing.', 'no_gi_focused', true),
    ('Japanese Necktie Control', 'japanese-necktie-control', 'Advanced front-headlock control associated with the Japanese Necktie finishing configuration.', 'no_gi_focused', true),
    ('Peruvian Necktie Control', 'peruvian-necktie-control', 'Advanced front-headlock control associated with the Peruvian Necktie finishing configuration.', 'no_gi_focused', true)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    applicability = excluded.applicability,
    is_active = excluded.is_active;

with mapping(slug, level, ord, parent_slug) as (
    values
        ('turtle', 'core', 10, null),
        ('compact-turtle', 'variant', 11, 'turtle'),
        ('open-turtle', 'variant', 12, 'turtle'),
        ('seated-turtle', 'variant', 13, 'turtle'),
        ('standing-turtle', 'variant', 14, 'turtle'),
        ('referees-position', 'advanced', 15, 'turtle'),

        ('side-turtle-control', 'core', 20, null),
        ('rear-turtle-control', 'core', 30, null),
        ('spiral-ride', 'variant', 31, 'rear-turtle-control'),
        ('tight-waist-control', 'variant', 32, 'rear-turtle-control'),
        ('claw-ride', 'variant', 33, 'rear-turtle-control'),
        ('breakdown-position', 'advanced', 34, 'rear-turtle-control'),

        ('front-headlock', 'core', 40, null),
        ('standing-front-headlock', 'core', 41, 'front-headlock'),
        ('kneeling-front-headlock', 'core', 42, 'front-headlock'),
        ('sprawl-front-headlock', 'core', 43, 'front-headlock'),
        ('arm-in-front-headlock', 'variant', 44, 'front-headlock'),
        ('chin-strap-front-headlock', 'variant', 45, 'front-headlock'),
        ('guillotine-control', 'variant', 46, 'front-headlock'),
        ('darce-control', 'variant', 47, 'front-headlock'),
        ('anaconda-control', 'variant', 48, 'front-headlock'),
        ('japanese-necktie-control', 'advanced', 49, 'front-headlock'),
        ('peruvian-necktie-control', 'advanced', 50, 'front-headlock')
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
    on a.slug = 'turtle'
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
        ('referees-position', 'Referee Position', false),
        ('tight-waist-control', 'Tight Waist', false),
        ('chin-strap-front-headlock', 'Chin Strap', false),
        ('darce-control', 'No-Gi Brabo Control', false),
        ('standing-front-headlock', 'Standing Headlock Control', false)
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
