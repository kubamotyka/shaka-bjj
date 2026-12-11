begin;

-- Shaka BJJ
-- 013 - Submissions: optional starting position for "new technique" suggestions
--
-- Lets a user say where a suggested technique starts, so a reviewer does not
-- have to guess it from free text. Optional, and only meaningful for
-- type = 'new_technique'.

alter table public.submissions
    add column if not exists position_id uuid
        references public.positions(id)
        on delete set null;

create index if not exists submissions_position_idx
    on public.submissions(position_id)
    where position_id is not null;

grant insert (position_id) on table public.submissions to authenticated;

commit;
