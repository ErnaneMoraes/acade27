-- Execute no Supabase: SQL Editor > New query
create table if not exists public.pcmg_study_progress (
  user_id uuid primary key references auth.users (id) on delete cascade,
  state_json jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.pcmg_study_progress enable row level security;

create policy "select own progress" on public.pcmg_study_progress
  for select using (auth.uid() = user_id);

create policy "insert own progress" on public.pcmg_study_progress
  for insert with check (auth.uid() = user_id);

create policy "update own progress" on public.pcmg_study_progress
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

create policy "delete own progress" on public.pcmg_study_progress
  for delete using (auth.uid() = user_id);
