begin;

-- Shaka BJJ
-- 003 - Seed Guard area
-- Recreates the currently confirmed Guard taxonomy: 47 positions.

insert into public.areas (name, slug, description, display_order, is_active)
values ('Guard','guard','Closed, open, half and other guard positions.',20,true)
on conflict (slug) do update set
  name=excluded.name, description=excluded.description,
  display_order=excluded.display_order, is_active=excluded.is_active;

insert into public.positions (name, slug, description, applicability, is_active)
values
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
  name=excluded.name, description=excluded.description,
  applicability=excluded.applicability, is_active=excluded.is_active;

with mapping(slug, level, ord, parent_slug) as (
values
('closed-guard','core',10,null),
('half-guard','core',20,null),
('knee-shield-half-guard','variant',21,'half-guard'),
('high-knee-shield','variant',22,'knee-shield-half-guard'),
('low-knee-shield','variant',23,'knee-shield-half-guard'),
('lockdown','variant',24,'half-guard'),
('half-butterfly-guard','variant',25,'half-guard'),
('deep-half-guard','core',26,'half-guard'),
('reverse-half-guard','variant',27,'half-guard'),
('octopus-half-guard','variant',28,'half-guard'),
('dogfight','core',29,'half-guard'),
('butterfly-guard','core',30,null),
('coyote-half-guard','variant',30,'half-guard'),
('waiter-guard','variant',31,'half-guard'),
('three-quarter-guard','variant',32,'half-guard'),
('quarter-guard','core',33,'half-guard'),
('seated-open-guard','core',40,null),
('single-butterfly-hook','variant',41,'butterfly-guard'),
('shin-to-shin-guard','core',42,'seated-open-guard'),
('sit-up-guard','core',43,'seated-open-guard'),
('koala-guard','variant',44,'seated-open-guard'),
('wrestle-up-position','core',45,'seated-open-guard'),
('supine-open-guard','core',50,null),
('feet-on-hips-guard','core',51,'supine-open-guard'),
('collar-and-sleeve-guard','core',52,'supine-open-guard'),
('spider-guard','core',53,'supine-open-guard'),
('lasso-guard','core',54,'supine-open-guard'),
('double-sleeve-guard','variant',55,'supine-open-guard'),
('de-la-riva-guard','core',60,null),
('deep-de-la-riva','variant',61,'de-la-riva-guard'),
('de-la-riva-x','variant',62,'de-la-riva-guard'),
('reverse-de-la-riva-guard','core',70,null),
('x-guard','core',80,null),
('reverse-x-guard','variant',81,'x-guard'),
('single-leg-x-guard','core',90,null),
('k-guard','core',100,null),
('reverse-k-guard','variant',101,'k-guard'),
('matrix-position','advanced',102,'de-la-riva-guard'),
('false-reap-position','advanced',103,'k-guard'),
('lapel-guard','core',110,'supine-open-guard'),
('worm-guard','variant',111,'lapel-guard'),
('squid-guard','variant',112,'lapel-guard'),
('lapel-lasso-guard','variant',113,'lapel-guard'),
('inverted-guard','core',120,'supine-open-guard'),
('tornado-guard','advanced',121,'inverted-guard'),
('rubber-guard','variant',130,'closed-guard'),
('williams-guard','variant',131,'closed-guard')
)
insert into public.position_areas (
 position_id, area_id, parent_position_id, display_level,
 display_order, is_primary, is_selectable
)
select p.id, a.id, parent.id, mapping.level, mapping.ord, true, true
from mapping
join public.positions p on p.slug=mapping.slug
join public.areas a on a.slug='guard'
left join public.positions parent on parent.slug=mapping.parent_slug
on conflict (position_id, area_id) do update set
 parent_position_id=excluded.parent_position_id,
 display_level=excluded.display_level,
 display_order=excluded.display_order,
 is_primary=excluded.is_primary,
 is_selectable=excluded.is_selectable;

with alias_data(slug, alias, abbreviation) as (
values
('knee-shield-half-guard','Z Guard',false),
('dogfight','Dog Fight Position',false),
('three-quarter-guard','3/4 Guard',true),
('quarter-guard','1/4 Guard',true),
('butterfly-guard','Full Butterfly Guard',false),
('koala-guard','Seated Single-Leg Guard',false),
('collar-and-sleeve-guard','Collar Sleeve Guard',false),
('de-la-riva-guard','DLR',true),
('reverse-de-la-riva-guard','RDLR',true),
('single-leg-x-guard','SLX',true),
('single-leg-x-guard','Straight Ashi Garami',false)
)
insert into public.position_aliases(position_id,alias,language_code,is_abbreviation)
select p.id, alias_data.alias, 'en', alias_data.abbreviation
from alias_data join public.positions p on p.slug=alias_data.slug
on conflict (alias,language_code) do update set
 position_id=excluded.position_id,
 is_abbreviation=excluded.is_abbreviation;

commit;
