begin;

-- Shaka BJJ
-- 014 - Admins and the owner can add techniques directly
--
-- 1. Row level security: staff (admin / owner) can read every technique
--    (including drafts) and create, change and delete techniques and their
--    positions. Everyone else keeps read-only access to published content.
-- 2. public.create_technique(): adds a technique, its starting position and
--    optionally a first video in ONE transaction, so a failure part-way
--    never leaves a half-created technique behind. It runs with the caller's
--    rights, so the policies above apply, and it refuses non-staff itself.

-- =========================================================
-- GRANTS
-- =========================================================

grant insert, update, delete on table
    public.techniques,
    public.technique_positions
to authenticated;

-- =========================================================
-- POLICIES: techniques
-- =========================================================

drop policy if exists "Staff can read all techniques" on public.techniques;
create policy "Staff can read all techniques"
on public.techniques for select to authenticated
using ((select public.is_staff()));

drop policy if exists "Staff can insert techniques" on public.techniques;
create policy "Staff can insert techniques"
on public.techniques for insert to authenticated
with check ((select public.is_staff()));

drop policy if exists "Staff can update techniques" on public.techniques;
create policy "Staff can update techniques"
on public.techniques for update to authenticated
using ((select public.is_staff()))
with check ((select public.is_staff()));

drop policy if exists "Staff can delete techniques" on public.techniques;
create policy "Staff can delete techniques"
on public.techniques for delete to authenticated
using ((select public.is_staff()));

-- =========================================================
-- POLICIES: technique_positions
-- =========================================================

drop policy if exists "Staff can read all technique positions" on public.technique_positions;
create policy "Staff can read all technique positions"
on public.technique_positions for select to authenticated
using ((select public.is_staff()));

drop policy if exists "Staff can insert technique positions" on public.technique_positions;
create policy "Staff can insert technique positions"
on public.technique_positions for insert to authenticated
with check ((select public.is_staff()));

drop policy if exists "Staff can update technique positions" on public.technique_positions;
create policy "Staff can update technique positions"
on public.technique_positions for update to authenticated
using ((select public.is_staff()))
with check ((select public.is_staff()));

drop policy if exists "Staff can delete technique positions" on public.technique_positions;
create policy "Staff can delete technique positions"
on public.technique_positions for delete to authenticated
using ((select public.is_staff()));

-- =========================================================
-- create_technique()
-- =========================================================

create or replace function public.create_technique(
    p_name text,
    p_description text,
    p_technique_type text,
    p_difficulty text,
    p_applicability text,
    p_position_id uuid,
    p_perspective text,
    p_youtube_video_id text default null,
    p_video_title text default null,
    p_channel_name text default null,
    p_start_seconds integer default null
)
returns table (new_technique_id uuid, new_technique_slug text)
language plpgsql
security invoker
set search_path = ''
as $$
declare
    v_base text;
    v_slug text;
    v_suffix integer := 1;
    v_technique_id uuid;
    v_video_id uuid;
    v_order integer;
begin
    if not public.is_staff() then
        raise exception 'Only admins can add techniques' using errcode = '42501';
    end if;

    if not exists (
        select 1 from public.positions p
        where p.id = p_position_id and p.is_active
    ) then
        raise exception 'Position not found' using errcode = 'P0002';
    end if;

    -- URL-friendly, unique slug: "Hip Bump Sweep!" -> hip-bump-sweep(-2, -3, ...)
    v_base := trim(both '-' from regexp_replace(lower(trim(p_name)), '[^a-z0-9]+', '-', 'g'));

    if v_base = '' then
        v_base := 'technique';
    end if;

    v_slug := v_base;

    while exists (select 1 from public.techniques t where t.slug = v_slug) loop
        v_suffix := v_suffix + 1;
        v_slug := v_base || '-' || v_suffix;
    end loop;

    insert into public.techniques (
        name, slug, description, technique_type, difficulty, applicability, status
    )
    values (
        trim(p_name),
        v_slug,
        nullif(trim(coalesce(p_description, '')), ''),
        p_technique_type,
        p_difficulty,
        p_applicability,
        'published'
    )
    returning id into v_technique_id;

    -- New techniques go to the end of the position's list.
    select coalesce(max(tp.display_order), 0) + 10
    into v_order
    from public.technique_positions tp
    where tp.position_id = p_position_id
      and tp.relation_type = 'start';

    insert into public.technique_positions (
        technique_id, position_id, relation_type, perspective, is_primary, display_order
    )
    values (
        v_technique_id, p_position_id, 'start', p_perspective, true, v_order
    );

    if nullif(trim(coalesce(p_youtube_video_id, '')), '') is not null then
        select v.id into v_video_id
        from public.videos v
        where v.youtube_video_id = p_youtube_video_id;

        if v_video_id is null then
            insert into public.videos (youtube_video_id, title, channel_name)
            values (
                p_youtube_video_id,
                nullif(trim(coalesce(p_video_title, '')), ''),
                nullif(trim(coalesce(p_channel_name, '')), '')
            )
            returning id into v_video_id;
        end if;

        insert into public.technique_videos (
            technique_id, video_id, start_seconds, is_primary, display_order
        )
        values (
            v_technique_id,
            v_video_id,
            case when p_start_seconds > 0 then p_start_seconds else null end,
            true,
            10
        );
    end if;

    return query select v_technique_id, v_slug;
end;
$$;

revoke execute on function public.create_technique(
    text, text, text, text, text, uuid, text, text, text, text, integer
) from public, anon;

grant execute on function public.create_technique(
    text, text, text, text, text, uuid, text, text, text, text, integer
) to authenticated;

commit;
