alter table public.vents
  add column if not exists visibility text not null default 'public'
    check (visibility in ('public', 'private')),
  add column if not exists safety_state text not null default 'approved'
    check (safety_state in ('pending', 'approved', 'restricted'));

drop policy if exists "Authenticated users can read active vents or their own" on public.vents;
create policy "Authenticated users can read discoverable vents or their own"
  on public.vents for select
  to authenticated
  using (
    (is_active = true and visibility = 'public' and safety_state = 'approved')
    or owner_voice_id = public.current_voice_id()
  );

drop policy if exists "Voices can delete their own vents" on public.vents;
create policy "Voices can delete their own vents"
  on public.vents for delete
  to authenticated
  using (owner_voice_id = public.current_voice_id());

alter table public.spaces
  add column if not exists vent_ids uuid[] not null default '{}';

drop policy if exists "Voices can update their own spaces" on public.spaces;
create policy "Voices can update their own spaces"
  on public.spaces for update
  to authenticated
  using (creator_voice_id = public.current_voice_id())
  with check (creator_voice_id = public.current_voice_id());

drop policy if exists "Voices can delete their own spaces" on public.spaces;
create policy "Voices can delete their own spaces"
  on public.spaces for delete
  to authenticated
  using (creator_voice_id = public.current_voice_id());

alter table public.echo_notes
  add column if not exists vent_id uuid references public.vents(id) on delete set null;
