begin;

-- =========================================================
-- SHAKA BJJ
-- 002 - POSITION ALIASES
-- =========================================================

create table if not exists public.position_aliases (
    id uuid primary key default gen_random_uuid(),

    position_id uuid not null
        references public.positions(id)
        on delete cascade,

    alias text not null,
    language_code varchar(10) not null default 'en',
    is_abbreviation boolean not null default false,

    created_at timestamptz not null default now(),

    constraint position_aliases_alias_not_blank
        check (char_length(trim(alias)) > 0),

    constraint position_aliases_unique
        unique (alias, language_code)
);

-- =========================================================
-- INDEXES
-- =========================================================

create index if not exists position_aliases_position_idx
    on public.position_aliases(position_id);

create index if not exists position_aliases_alias_idx
    on public.position_aliases(alias);

-- =========================================================
-- ROW LEVEL SECURITY
-- =========================================================

alter table public.position_aliases
    enable row level security;

-- =========================================================
-- PUBLIC READ ACCESS
-- =========================================================

grant select
on table public.position_aliases
to anon, authenticated;

-- =========================================================
-- POLICIES
-- =========================================================

drop policy if exists "Public can read aliases"
on public.position_aliases;

create policy "Public can read aliases"
on public.position_aliases
for select
to anon, authenticated
using (
    exists (
        select 1
        from public.positions p
        where p.id = position_aliases.position_id
          and p.is_active = true
    )
);

commit;
