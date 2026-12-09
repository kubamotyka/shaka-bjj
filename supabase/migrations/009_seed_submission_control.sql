begin;

-- =========================================================
-- SHAKA BJJ
-- 009_seed_submission_control.sql
-- Area: Submission Control
-- =========================================================

insert into public.areas (name, slug, description, display_order, is_active)
values (
    'Submission Control',
    'submission-control',
    'Positions focused on controlling submission setups.',
    80,
    true
)
on conflict (slug) do update set
    name = excluded.name,
    description = excluded.description,
    display_order = excluded.display_order,
    is_active = excluded.is_active;


-- =========================================================
-- SHAKA BJJ
-- 009_seed_submission_control.sql
-- Area: Submission Control
-- =========================================================

insert into public.positions (name, slug, description, applicability)
values
('Armbar Control','armbar-control','Control configuration isolating the opponent''s arm and shoulder line before or during an armbar finishing sequence.','both'),
('Mounted Armbar Position','mounted-armbar-position','Armbar control reached from mount with the attacker controlling the opponent''s upper body and isolated arm.','both'),
('Top Armbar Position','top-armbar-position','Top-position armbar control used to isolate the opponent''s arm while maintaining positional pressure.','both'),
('Kimura Control','kimura-control','Figure-four shoulder control used to isolate the opponent''s arm and connect upper-body control with submissions, transitions, and back takes.','both'),
('Kimura Trap','kimura-trap','Control system based on maintaining a Kimura grip while transitioning around the opponent or exposing the back.','both'),
('T-Kimura Position','t-kimura-position','Kimura-based control configuration using strong perpendicular body positioning relative to the opponent.','both'),
('Americana Control','americana-control','Figure-four shoulder-control configuration associated with the Americana submission.','both'),
('Triangle Control','triangle-control','Control configuration using the legs to isolate the opponent''s head and one arm.','both'),
('Front Triangle','front-triangle','Standard front-facing triangle configuration controlling the opponent''s head and arm.','both'),
('Mounted Triangle','mounted-triangle','Triangle control established from a mounted top position.','both'),
('Side Triangle','side-triangle','Triangle configuration established from a side-oriented angle relative to the opponent.','both'),
('Reverse Triangle','reverse-triangle','Triangle configuration using a reversed leg orientation relative to a standard triangle.','both'),
('Back Triangle','back-triangle','Triangle configuration established while controlling the opponent from behind.','both'),
('Omoplata Position','omoplata-position','Shoulder-control configuration using the legs to isolate the opponent''s arm and shoulder.','both'),
('Reverse Omoplata','reverse-omoplata','Reverse-oriented variation of Omoplata shoulder control.','both'),
('Monoplata Position','monoplata-position','Shoulder-control configuration related to mount and Omoplata mechanics.','both'),
('Tarikoplata Position','tarikoplata-position','Rotational shoulder-control configuration related to Kimura and Omoplata mechanics.','both'),
('Baratoplata Position','baratoplata-position','Shoulder-control configuration using rotational arm isolation and leg-assisted control.','both'),
('Guillotine Control','guillotine-control','Front head-and-neck control used to establish Guillotine submission mechanics.','both'),
('Arm-In Guillotine Control','arm-in-guillotine-control','Guillotine control configuration trapping one of the opponent''s arms together with the neck.','both'),
('Arm-Out Guillotine Control','arm-out-guillotine-control','Guillotine control configuration focused primarily on the opponent''s neck without trapping an arm.','both'),
('High-Elbow Guillotine Control','high-elbow-guillotine-control','Guillotine control using a high-elbow finishing structure.','no_gi_focused'),
('D''Arce Control','darce-control','Head-and-arm control configuration used to establish D''Arce choke mechanics.','both'),
('Anaconda Control','anaconda-control','Head-and-arm control configuration used to establish Anaconda choke mechanics.','both'),
('Arm-Triangle Control','arm-triangle-control','Head-and-arm control isolating the opponent''s neck against their own shoulder.','both'),
('Crucifix','crucifix','Control position isolating both of the opponent''s arms while exposing the neck and upper body.','both'),
('Reverse Crucifix','reverse-crucifix','Reverse-oriented Crucifix configuration providing upper-body and arm isolation.','both'),
('Truck Position','truck-position','Lower-body and hip-control configuration providing access to back exposure, leg control, and rotational attacks.','no_gi_focused'),
('Twister Control','twister-control','Rotational upper- and lower-body control configuration associated with the Twister system.','no_gi_focused'),
('Electric Chair Position','electric-chair-position','Leg and hip-control configuration commonly reached from Lockdown.','both'),
('Gift Wrap','gift-wrap','Upper-body control configuration trapping one of the opponent''s arms across the body.','both')
on conflict (slug) do update set
name = excluded.name,
description = excluded.description,
applicability = excluded.applicability;

with submission_control_data (position_slug,parent_slug,display_level,display_order) as (
values
('armbar-control',null,'core',10),
('mounted-armbar-position','armbar-control','variant',11),
('top-armbar-position','armbar-control','variant',12),
('kimura-control',null,'core',20),
('kimura-trap','kimura-control','variant',21),
('t-kimura-position','kimura-control','variant',22),
('americana-control',null,'core',30),
('triangle-control',null,'core',40),
('front-triangle','triangle-control','variant',41),
('mounted-triangle','triangle-control','variant',42),
('side-triangle','triangle-control','variant',43),
('reverse-triangle','triangle-control','variant',44),
('back-triangle','triangle-control','variant',45),
('omoplata-position',null,'core',50),
('reverse-omoplata','omoplata-position','advanced',51),
('monoplata-position','omoplata-position','advanced',52),
('tarikoplata-position','omoplata-position','advanced',53),
('baratoplata-position','omoplata-position','advanced',54),
('guillotine-control',null,'core',60),
('arm-in-guillotine-control','guillotine-control','variant',61),
('arm-out-guillotine-control','guillotine-control','variant',62),
('high-elbow-guillotine-control','guillotine-control','advanced',63),
('darce-control',null,'core',70),
('anaconda-control',null,'core',80),
('arm-triangle-control',null,'core',90),
('crucifix',null,'core',100),
('reverse-crucifix','crucifix','variant',101),
('truck-position',null,'advanced',110),
('twister-control','truck-position','advanced',111),
('electric-chair-position',null,'advanced',120),
('gift-wrap',null,'core',130)
)
insert into public.position_areas (position_id,area_id,parent_position_id,display_level,display_order,is_primary)
select child.id,area.id,parent.id,scd.display_level,scd.display_order,
not exists (
 select 1 from public.position_areas existing_primary
 where existing_primary.position_id = child.id
 and existing_primary.is_primary = true
 and existing_primary.area_id <> area.id
)
from submission_control_data scd
join public.positions child on child.slug = scd.position_slug
left join public.positions parent on parent.slug = scd.parent_slug
join public.areas area on area.slug = 'submission-control'
on conflict (position_id, area_id) do update set
parent_position_id = excluded.parent_position_id,
display_level = excluded.display_level,
display_order = excluded.display_order;

insert into public.position_aliases (position_id,alias,language_code,is_abbreviation)
select p.id,alias_data.alias,'en',alias_data.is_abbreviation
from (
values
('arm-triangle-control','Head-and-Arm Choke Position',false),
('high-elbow-guillotine-control','Marcelotine Position',false),
('triangle-control','Triangle Position',false),
('front-triangle','Standard Triangle',false),
('kimura-control','Figure-Four Shoulder Control',false),
('darce-control','No-Gi Brabo Control',false),
('gift-wrap','Gift Wrap Control',false)
) as alias_data(position_slug,alias,is_abbreviation)
join public.positions p on p.slug = alias_data.position_slug
on conflict (alias, language_code) do nothing;

do $$
declare
 submission_control_area_id uuid;
 submission_control_count integer;
begin
 select id into submission_control_area_id from public.areas where slug = 'submission-control';
 if submission_control_area_id is null then
  raise exception 'Required area "submission-control" does not exist';
 end if;
 select count(*) into submission_control_count from public.position_areas where area_id = submission_control_area_id;
 if submission_control_count <> 31 then
  raise exception 'Expected 31 Submission Control positions, found %', submission_control_count;
 end if;
end $$;

commit;