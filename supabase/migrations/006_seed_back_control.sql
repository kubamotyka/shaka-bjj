begin;

-- Shaka BJJ
-- 006 - Seed Back Control area

insert into public.areas (name, slug, description, display_order, is_active)
values (
    'Back Control',
    'back-control',
    'Positions used to control and attack from the opponent''s back.',
    50,
    true
)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    display_order = excluded.display_order,
    is_active = excluded.is_active;

insert into public.positions (name, slug, description, applicability, is_active)
values
    ('Back Control', 'back-control', 'General control established behind the opponent with access to the back.', 'both', true),
    ('Seated Back Control', 'seated-back-control', 'Back control with the controlling athlete seated behind the opponent.', 'both', true),
    ('Back Control with Two Hooks', 'back-control-two-hooks', 'Back control with both feet established as hooks inside the opponent''s legs.', 'both', true),
    ('Back Control with One Hook', 'back-control-one-hook', 'Back control maintained with one primary hook inside the opponent''s leg.', 'both', true),
    ('Body-Triangle Back Control', 'body-triangle-back-control', 'Back control using a figure-four body triangle around the opponent''s torso.', 'both', true),
    ('Back Control without Hooks', 'back-control-without-hooks', 'Back control maintained without conventional hooks or a body triangle.', 'both', true),
    ('Turtle Back Control', 'turtle-back-control', 'Back-oriented control established against an opponent in turtle.', 'both', true),
    ('Standing Back Control', 'standing-back-control', 'Back control maintained while both athletes remain standing.', 'both', true),
    ('Chair-Sit Position', 'chair-sit-position', 'Transitional back-control position created by rotating behind a seated or turning opponent.', 'both', true),
    ('Crab Ride', 'crab-ride', 'Leg-based control behind the opponent used to expose and maintain the back.', 'both', true),
    ('Twister Hook Back Control', 'twister-hook-back-control', 'Back-control configuration using a twister hook to isolate and control one leg.', 'both', true),
    ('Seatbelt Control', 'seatbelt-control', 'Upper-body back control using one arm over the shoulder and one arm under the armpit.', 'both', true),
    ('Straightjacket Control', 'straightjacket-control', 'Advanced back-control system that traps and isolates the opponent''s arms.', 'no_gi_focused', true),
    ('Gift-Wrap Back Control', 'gift-wrap-back-control', 'Back-control configuration using a trapped arm across the opponent''s body.', 'both', true)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    applicability = excluded.applicability,
    is_active = excluded.is_active;

with mapping(slug, level, ord, parent_slug) as (
    values
        ('back-control', 'core', 10, null),
        ('seated-back-control', 'core', 20, 'back-control'),
        ('back-control-two-hooks', 'core', 21, 'seated-back-control'),
        ('back-control-one-hook', 'core', 22, 'seated-back-control'),
        ('body-triangle-back-control', 'core', 23, 'seated-back-control'),
        ('back-control-without-hooks', 'core', 24, 'seated-back-control'),
        ('seatbelt-control', 'variant', 25, 'back-control'),
        ('straightjacket-control', 'variant', 26, 'back-control'),
        ('turtle-back-control', 'core', 30, 'back-control'),
        ('standing-back-control', 'variant', 40, 'back-control'),
        ('chair-sit-position', 'variant', 50, 'back-control'),
        ('crab-ride', 'variant', 60, 'back-control'),
        ('twister-hook-back-control', 'variant', 61, 'back-control'),
        ('gift-wrap-back-control', 'advanced', 70, 'back-control')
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
    on a.slug = 'back-control'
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
        ('back-control-two-hooks', 'Back Mount', false),
        ('body-triangle-back-control', 'Figure-Four Back Control', false),
        ('seatbelt-control', 'Harness Control', false),
        ('straightjacket-control', 'Straight Jacket Control', false)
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
