begin;

-- Shaka BJJ
-- 011 - User profiles, roles and community submissions
--
-- Roles:
--   user   - can submit new techniques, new videos and reports
--            (broken link / incorrect information)
--   admin  - everything above, plus: manage videos, review submissions,
--            ban/unban regular users
--   owner  - everything above, plus: promote/demote admins
--            (exactly one owner is allowed)
--
-- Visitors without an account can only read public content.
--
-- AFTER RUNNING THIS MIGRATION: sign up in the app, then make yourself the
-- owner (run once in the Supabase SQL editor):
--
--   update public.profiles set role = 'owner' where email = 'you@example.com';

-- =========================================================
-- SHARED UPDATED_AT TRIGGER FUNCTION
-- (same definition as in 001; safe to run again)
-- =========================================================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

-- =========================================================
-- ENUMS
-- =========================================================

do $$
begin
    if not exists (
        select 1 from pg_type
        where typname = 'user_role'
          and typnamespace = 'public'::regnamespace
    ) then
        create type public.user_role as enum ('user', 'admin', 'owner');
    end if;

    if not exists (
        select 1 from pg_type
        where typname = 'submission_type'
          and typnamespace = 'public'::regnamespace
    ) then
        create type public.submission_type as enum (
            'new_technique',
            'new_video',
            'broken_link',
            'incorrect_info'
        );
    end if;

    if not exists (
        select 1 from pg_type
        where typname = 'submission_status'
          and typnamespace = 'public'::regnamespace
    ) then
        create type public.submission_status as enum (
            'pending',
            'approved',
            'rejected'
        );
    end if;
end;
$$;

-- =========================================================
-- PROFILES
-- One row per auth user. Created automatically on sign-up.
-- Clients can only read; changes go through the functions below.
-- =========================================================

create table if not exists public.profiles (
    id uuid primary key
        references auth.users(id)
        on delete cascade,
    email text,
    display_name text,
    role public.user_role not null default 'user',
    is_banned boolean not null default false,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    constraint profiles_display_name_length
        check (display_name is null or char_length(display_name) <= 100)
);

-- Exactly one owner is allowed.
create unique index if not exists profiles_single_owner_idx
    on public.profiles(role)
    where role = 'owner';

create index if not exists profiles_role_idx
    on public.profiles(role);

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- =========================================================
-- CREATE PROFILE ON SIGN-UP (email/password and Google)
-- =========================================================

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    insert into public.profiles (id, email, display_name)
    values (
        new.id,
        new.email,
        coalesce(
            new.raw_user_meta_data ->> 'full_name',
            new.raw_user_meta_data ->> 'name'
        )
    )
    on conflict (id) do nothing;

    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Backfill users that signed up before this migration.
insert into public.profiles (id, email)
select u.id, u.email
from auth.users u
on conflict (id) do nothing;

-- =========================================================
-- ROLE HELPERS
-- A banned user has no role (NULL), so every permission check fails.
-- =========================================================

create or replace function public.current_user_role()
returns public.user_role
language sql
stable
security definer
set search_path = ''
as $$
    select p.role
    from public.profiles p
    where p.id = (select auth.uid())
      and p.is_banned = false
$$;

create or replace function public.is_staff()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select coalesce(public.current_user_role() in ('admin', 'owner'), false)
$$;

-- =========================================================
-- USER MANAGEMENT FUNCTIONS
-- =========================================================

create or replace function public.set_user_banned(
    target_user_id uuid,
    banned boolean
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
    caller_role public.user_role := public.current_user_role();
    target_role public.user_role;
begin
    if caller_role is null or caller_role = 'user' then
        raise exception 'Not authorized' using errcode = '42501';
    end if;

    if target_user_id = (select auth.uid()) then
        raise exception 'You cannot ban or unban yourself' using errcode = '42501';
    end if;

    select p.role into target_role
    from public.profiles p
    where p.id = target_user_id;

    if target_role is null then
        raise exception 'User not found' using errcode = 'P0002';
    end if;

    if target_role = 'owner' then
        raise exception 'The owner cannot be banned' using errcode = '42501';
    end if;

    if caller_role = 'admin' and target_role <> 'user' then
        raise exception 'Admins can only manage regular users' using errcode = '42501';
    end if;

    update public.profiles
    set is_banned = banned
    where id = target_user_id;
end;
$$;

create or replace function public.set_user_role(
    target_user_id uuid,
    new_role public.user_role
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
    target_role public.user_role;
begin
    if public.current_user_role() is distinct from 'owner' then
        raise exception 'Only the owner can change roles' using errcode = '42501';
    end if;

    if new_role = 'owner' then
        raise exception 'Ownership cannot be assigned' using errcode = '42501';
    end if;

    if target_user_id = (select auth.uid()) then
        raise exception 'You cannot change your own role' using errcode = '42501';
    end if;

    select p.role into target_role
    from public.profiles p
    where p.id = target_user_id;

    if target_role is null then
        raise exception 'User not found' using errcode = 'P0002';
    end if;

    if target_role = 'owner' then
        raise exception 'The owner role cannot be changed' using errcode = '42501';
    end if;

    update public.profiles
    set role = new_role
    where id = target_user_id;
end;
$$;

revoke execute on function public.current_user_role() from public, anon;
revoke execute on function public.is_staff() from public, anon;
revoke execute on function public.set_user_banned(uuid, boolean) from public, anon;
revoke execute on function public.set_user_role(uuid, public.user_role) from public, anon;
revoke execute on function public.handle_new_user() from public, anon, authenticated;

grant execute on function public.current_user_role() to authenticated;
grant execute on function public.is_staff() to authenticated;
grant execute on function public.set_user_banned(uuid, boolean) to authenticated;
grant execute on function public.set_user_role(uuid, public.user_role) to authenticated;

-- =========================================================
-- SUBMISSIONS
-- Reports and suggestions from logged-in users.
-- =========================================================

create table if not exists public.submissions (
    id uuid primary key default gen_random_uuid(),
    submitted_by uuid not null default auth.uid()
        references public.profiles(id)
        on delete cascade,
    type public.submission_type not null,
    status public.submission_status not null default 'pending',
    technique_id uuid
        references public.techniques(id)
        on delete set null,
    video_id uuid
        references public.videos(id)
        on delete set null,
    youtube_url text,
    title text,
    message text,
    reviewed_by uuid
        references public.profiles(id)
        on delete set null,
    reviewed_at timestamptz,
    review_note text,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    constraint submissions_title_length
        check (title is null or char_length(title) <= 200),
    constraint submissions_url_length
        check (youtube_url is null or char_length(youtube_url) <= 500),
    constraint submissions_message_length
        check (message is null or char_length(message) <= 2000),
    constraint submissions_review_note_length
        check (review_note is null or char_length(review_note) <= 2000),
    constraint submissions_type_requirements
        check (
            case type
                when 'new_technique' then
                    char_length(trim(coalesce(title, ''))) > 0
                when 'new_video' then
                    char_length(trim(coalesce(youtube_url, ''))) > 0
                    and technique_id is not null
                when 'broken_link' then
                    video_id is not null
                when 'incorrect_info' then
                    char_length(trim(coalesce(message, ''))) > 0
                    and (technique_id is not null or video_id is not null)
            end
        )
);

create index if not exists submissions_status_idx
    on public.submissions(status, created_at desc);

create index if not exists submissions_submitted_by_idx
    on public.submissions(submitted_by);

drop trigger if exists submissions_set_updated_at on public.submissions;
create trigger submissions_set_updated_at
before update on public.submissions
for each row execute function public.set_updated_at();

-- Record who reviewed a submission and when (cannot be forged by the client).
create or replace function public.stamp_submission_review()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    if new.status is distinct from old.status then
        new.reviewed_by := (select auth.uid());
        new.reviewed_at := now();
    end if;

    return new;
end;
$$;

drop trigger if exists submissions_stamp_review on public.submissions;
create trigger submissions_stamp_review
before update on public.submissions
for each row execute function public.stamp_submission_review();

-- Limit spam: at most 20 pending submissions per user.
-- A BEFORE ROW trigger sees rows inserted earlier in the same statement,
-- so this also holds for bulk inserts.
create or replace function public.enforce_submission_limit()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    if (
        select count(*)
        from public.submissions s
        where s.submitted_by = new.submitted_by
          and s.status = 'pending'
    ) >= 20 then
        raise exception 'Too many pending submissions (limit is 20)'
            using errcode = 'P0001';
    end if;

    return new;
end;
$$;

drop trigger if exists submissions_enforce_limit on public.submissions;
create trigger submissions_enforce_limit
before insert on public.submissions
for each row execute function public.enforce_submission_limit();

-- =========================================================
-- ROW LEVEL SECURITY
-- =========================================================

alter table public.profiles enable row level security;
alter table public.submissions enable row level security;

-- ---------------------------------------------------------
-- GRANTS (column-level where it matters)
-- ---------------------------------------------------------

revoke all on table public.profiles from anon, authenticated;
grant select on table public.profiles to authenticated;

revoke all on table public.submissions from anon, authenticated;
grant select, delete on table public.submissions to authenticated;
grant insert (
    submitted_by,
    type,
    technique_id,
    video_id,
    youtube_url,
    title,
    message
) on table public.submissions to authenticated;
grant update (status, review_note) on table public.submissions to authenticated;

grant insert, update, delete on table
    public.videos,
    public.technique_videos
to authenticated;

-- ---------------------------------------------------------
-- PROFILES POLICIES
-- ---------------------------------------------------------

drop policy if exists "Users can read own profile" on public.profiles;
create policy "Users can read own profile"
on public.profiles for select to authenticated
using (id = (select auth.uid()));

drop policy if exists "Staff can read all profiles" on public.profiles;
create policy "Staff can read all profiles"
on public.profiles for select to authenticated
using ((select public.is_staff()));

-- ---------------------------------------------------------
-- SUBMISSIONS POLICIES
-- ---------------------------------------------------------

drop policy if exists "Users can read own submissions" on public.submissions;
create policy "Users can read own submissions"
on public.submissions for select to authenticated
using (submitted_by = (select auth.uid()));

drop policy if exists "Staff can read all submissions" on public.submissions;
create policy "Staff can read all submissions"
on public.submissions for select to authenticated
using ((select public.is_staff()));

-- Any non-banned user may submit (the pending limit is enforced by a trigger).
drop policy if exists "Users can create own submissions" on public.submissions;
create policy "Users can create own submissions"
on public.submissions for insert to authenticated
with check (
    submitted_by = (select auth.uid())
    and (select public.current_user_role()) is not null
);

drop policy if exists "Staff can review submissions" on public.submissions;
create policy "Staff can review submissions"
on public.submissions for update to authenticated
using ((select public.is_staff()))
with check ((select public.is_staff()));

drop policy if exists "Users can withdraw own pending submissions" on public.submissions;
create policy "Users can withdraw own pending submissions"
on public.submissions for delete to authenticated
using (
    submitted_by = (select auth.uid())
    and status = 'pending'
);

drop policy if exists "Staff can delete submissions" on public.submissions;
create policy "Staff can delete submissions"
on public.submissions for delete to authenticated
using ((select public.is_staff()));

-- ---------------------------------------------------------
-- VIDEO MANAGEMENT POLICIES (admin and owner)
-- ---------------------------------------------------------

drop policy if exists "Staff can read all videos" on public.videos;
create policy "Staff can read all videos"
on public.videos for select to authenticated
using ((select public.is_staff()));

drop policy if exists "Staff can insert videos" on public.videos;
create policy "Staff can insert videos"
on public.videos for insert to authenticated
with check ((select public.is_staff()));

drop policy if exists "Staff can update videos" on public.videos;
create policy "Staff can update videos"
on public.videos for update to authenticated
using ((select public.is_staff()))
with check ((select public.is_staff()));

drop policy if exists "Staff can delete videos" on public.videos;
create policy "Staff can delete videos"
on public.videos for delete to authenticated
using ((select public.is_staff()));

drop policy if exists "Staff can read all technique videos" on public.technique_videos;
create policy "Staff can read all technique videos"
on public.technique_videos for select to authenticated
using ((select public.is_staff()));

drop policy if exists "Staff can insert technique videos" on public.technique_videos;
create policy "Staff can insert technique videos"
on public.technique_videos for insert to authenticated
with check ((select public.is_staff()));

drop policy if exists "Staff can update technique videos" on public.technique_videos;
create policy "Staff can update technique videos"
on public.technique_videos for update to authenticated
using ((select public.is_staff()))
with check ((select public.is_staff()));

drop policy if exists "Staff can delete technique videos" on public.technique_videos;
create policy "Staff can delete technique videos"
on public.technique_videos for delete to authenticated
using ((select public.is_staff()));

commit;