-- Ventvo Initial Backend Schema & Row-Level Security
-- Enforces strict separation between private auth.users accounts and public Ventvo Voices.

create extension if not exists "pgcrypto";

-- ============================================================================
-- 1. Public Ventvo Voices (never stores email, password, or account_id)
-- ============================================================================
create table if not exists public.voices (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) > 0),
  mark text not null check (char_length(trim(mark)) > 0),
  seed_id text,
  expression text,
  resonance text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.voices enable row level security;

create policy "Authenticated users can read public voices"
  on public.voices for select
  to authenticated
  using (true);

-- ============================================================================
-- 2. Private Account <-> Voice Bridge (RLS locked strictly to auth.uid())
-- ============================================================================
create table if not exists public.account_voices (
  account_id uuid primary key references auth.users(id) on delete cascade,
  voice_id uuid unique not null references public.voices(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.account_voices enable row level security;

create policy "Accounts can read only their own voice mapping"
  on public.account_voices for select
  to authenticated
  using (auth.uid() = account_id);

-- Security-definer helper resolving the caller's public voice_id without exposing account_id
create or replace function public.current_voice_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select voice_id
  from public.account_voices
  where account_id = auth.uid()
  limit 1;
$$;

revoke all on function public.current_voice_id() from public;
grant execute on function public.current_voice_id() to authenticated;

create policy "Owners can update their own voice"
  on public.voices for update
  to authenticated
  using (id = public.current_voice_id())
  with check (id = public.current_voice_id());

-- Atomic RPC to claim or create the caller's Voice on onboarding / sign-in
create or replace function public.claim_or_create_voice(
  p_name text,
  p_mark text,
  p_seed_id text default null,
  p_expression text default null,
  p_resonance text default null
)
returns public.voices
language plpgsql
security definer
set search_path = public
as $$
declare
  v_account_id uuid := auth.uid();
  v_existing_voice public.voices;
  v_created_voice public.voices;
begin
  if v_account_id is null then
    raise exception 'Authentication required';
  end if;

  select v.*
    into v_existing_voice
    from public.voices v
    join public.account_voices av on av.voice_id = v.id
   where av.account_id = v_account_id
   limit 1;

  if v_existing_voice.id is not null then
    return v_existing_voice;
  end if;

  insert into public.voices (name, mark, seed_id, expression, resonance)
  values (
    coalesce(nullif(trim(p_name), ''), 'Voice'),
    coalesce(nullif(trim(p_mark), ''), '◇'),
    nullif(trim(p_seed_id), ''),
    nullif(trim(p_expression), ''),
    nullif(trim(p_resonance), '')
  )
  returning * into v_created_voice;

  insert into public.account_voices (account_id, voice_id)
  values (v_account_id, v_created_voice.id);

  return v_created_voice;
end;
$$;

revoke all on function public.claim_or_create_voice(text, text, text, text, text) from public;
grant execute on function public.claim_or_create_voice(text, text, text, text, text) to authenticated;

-- ============================================================================
-- 3. Spaces & Vents (Moments)
-- ============================================================================
create table if not exists public.spaces (
  id uuid primary key default gen_random_uuid(),
  mode text not null check (mode in ('justListen', 'openDiscussion')),
  originating_vent_id uuid,
  creator_voice_id uuid not null references public.voices(id) on delete cascade,
  creator_voice_mark text not null,
  created_at timestamptz not null default now()
);

alter table public.spaces enable row level security;

create policy "Authenticated users can read spaces"
  on public.spaces for select
  to authenticated
  using (true);

create policy "Voices can create their own spaces"
  on public.spaces for insert
  to authenticated
  with check (creator_voice_id = public.current_voice_id());

create table if not exists public.vents (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.spaces(id) on delete cascade,
  owner_voice_id uuid not null references public.voices(id) on delete cascade,
  voice_name text,
  voice_mark text not null,
  voice_seed_id text,
  content text not null check (char_length(trim(content)) >= 3),
  originating_crash_out_id text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.vents enable row level security;

create policy "Authenticated users can read active vents or their own"
  on public.vents for select
  to authenticated
  using (is_active = true or owner_voice_id = public.current_voice_id());

create policy "Voices can create their own vents"
  on public.vents for insert
  to authenticated
  with check (owner_voice_id = public.current_voice_id());

create policy "Voices can update lifecycle of their own vents"
  on public.vents for update
  to authenticated
  using (owner_voice_id = public.current_voice_id())
  with check (owner_voice_id = public.current_voice_id());

-- ============================================================================
-- 4. Just Listen Presence ("Heard") & Open Discussion Echoes / Echo Notes
-- ============================================================================
create table if not exists public.space_heard_acknowledgements (
  space_id uuid not null references public.spaces(id) on delete cascade,
  voice_id uuid not null references public.voices(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (space_id, voice_id)
);

alter table public.space_heard_acknowledgements enable row level security;

create policy "Authenticated users can read heard counts"
  on public.space_heard_acknowledgements for select
  to authenticated
  using (true);

create policy "Voices can mark a space as heard"
  on public.space_heard_acknowledgements for insert
  to authenticated
  with check (voice_id = public.current_voice_id());

create table if not exists public.echoes (
  id uuid primary key default gen_random_uuid(),
  space_id uuid not null references public.spaces(id) on delete cascade,
  author_voice_id uuid not null references public.voices(id) on delete cascade,
  voice_mark text not null,
  content text not null check (char_length(trim(content)) > 0),
  created_at timestamptz not null default now()
);

alter table public.echoes enable row level security;

create policy "Authenticated users can read echoes"
  on public.echoes for select
  to authenticated
  using (true);

-- Enforces: caller owns author_voice_id, is NOT the space creator, and space is Open Discussion
create policy "Eligible voices can leave echoes in open discussion spaces"
  on public.echoes for insert
  to authenticated
  with check (
    author_voice_id = public.current_voice_id()
    and exists (
      select 1
        from public.spaces s
       where s.id = space_id
         and s.mode = 'openDiscussion'
         and s.creator_voice_id <> public.current_voice_id()
    )
  );

create table if not exists public.echo_notes (
  id uuid primary key default gen_random_uuid(),
  echo_id uuid not null references public.echoes(id) on delete cascade,
  space_id uuid not null references public.spaces(id) on delete cascade,
  author_voice_id uuid not null references public.voices(id) on delete cascade,
  voice_mark text not null,
  content text not null check (char_length(trim(content)) > 0),
  created_at timestamptz not null default now()
);

alter table public.echo_notes enable row level security;

create policy "Authenticated users can read echo notes"
  on public.echo_notes for select
  to authenticated
  using (true);

create policy "Eligible voices can add echo notes in open discussion spaces"
  on public.echo_notes for insert
  to authenticated
  with check (
    author_voice_id = public.current_voice_id()
    and exists (
      select 1
        from public.spaces s
       where s.id = space_id
         and s.mode = 'openDiscussion'
    )
  );

-- ============================================================================
-- 5. Resonance Connections (Participant-scoped & lifecycle-enforced)
-- ============================================================================
create table if not exists public.resonance_connections (
  id uuid primary key default gen_random_uuid(),
  source_voice_id uuid not null references public.voices(id) on delete cascade,
  target_voice_id uuid not null references public.voices(id) on delete cascade,
  originating_vent_id uuid references public.vents(id) on delete set null,
  originating_space_id uuid references public.spaces(id) on delete set null,
  status text not null default 'suggested'
    check (status in ('suggested', 'accepted', 'active', 'closed', 'blocked')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (source_voice_id <> target_voice_id)
);

alter table public.resonance_connections enable row level security;

create policy "Participants can view their own resonance connections"
  on public.resonance_connections for select
  to authenticated
  using (
    source_voice_id = public.current_voice_id()
    or target_voice_id = public.current_voice_id()
  );

create policy "Source voice can suggest a resonance connection"
  on public.resonance_connections for insert
  to authenticated
  with check (
    source_voice_id = public.current_voice_id()
    and status = 'suggested'
  );

create policy "Participants can transition resonance connection lifecycle"
  on public.resonance_connections for update
  to authenticated
  using (
    source_voice_id = public.current_voice_id()
    or target_voice_id = public.current_voice_id()
  )
  with check (
    (status = 'accepted' and target_voice_id = public.current_voice_id())
    or (
      status in ('active', 'closed', 'blocked')
      and (
        source_voice_id = public.current_voice_id()
        or target_voice_id = public.current_voice_id()
      )
    )
  );

-- ============================================================================
-- 6. Private Crash Outs & Wider Crash Out Space Replies
-- ============================================================================
create table if not exists public.crash_outs (
  id uuid primary key default gen_random_uuid(),
  owner_voice_id uuid not null references public.voices(id) on delete cascade,
  text_content text not null check (char_length(trim(text_content)) > 0),
  status text not null default 'keptPrivate'
    check (status in ('keptPrivate', 'spaceEntered')),
  space_id text,
  matched_experience_id text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.crash_outs enable row level security;

create policy "Owners can read only their own private crash outs"
  on public.crash_outs for select
  to authenticated
  using (owner_voice_id = public.current_voice_id());

create policy "Owners can create their own private crash outs"
  on public.crash_outs for insert
  to authenticated
  with check (owner_voice_id = public.current_voice_id());

create policy "Owners can update their own private crash outs"
  on public.crash_outs for update
  to authenticated
  using (owner_voice_id = public.current_voice_id())
  with check (owner_voice_id = public.current_voice_id());

create policy "Owners can delete their own private crash outs"
  on public.crash_outs for delete
  to authenticated
  using (owner_voice_id = public.current_voice_id());

create table if not exists public.crash_out_space_replies (
  id uuid primary key default gen_random_uuid(),
  space_id text not null,
  experience_id text not null,
  reply_to_id uuid references public.crash_out_space_replies(id) on delete set null,
  author_voice_id uuid not null references public.voices(id) on delete cascade,
  voice_name text,
  voice_mark text,
  content text not null check (char_length(trim(content)) > 0),
  created_at timestamptz not null default now()
);

alter table public.crash_out_space_replies enable row level security;

create policy "Authenticated users can read crash out space replies"
  on public.crash_out_space_replies for select
  to authenticated
  using (true);

create policy "Voices can post replies as themselves"
  on public.crash_out_space_replies for insert
  to authenticated
  with check (author_voice_id = public.current_voice_id());