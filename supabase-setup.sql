-- Run once in the Supabase SQL Editor for the 1-minute fox video archive.
create table if not exists public.veo_prompt_archive (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  food text not null,
  signature text not null,
  prompt text not null,
  omni_prompt text,
  flow_prompt text,
  summary text,
  storyboard text,
  created_at timestamptz not null default now(),
  unique (user_id, signature)
);

alter table public.veo_prompt_archive enable row level security;
revoke all on table public.veo_prompt_archive from anon, authenticated;
grant select, insert, update, delete on table public.veo_prompt_archive to authenticated;

drop policy if exists "Users manage own VEO archive" on public.veo_prompt_archive;
create policy "Users manage own VEO archive" on public.veo_prompt_archive
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create index if not exists veo_prompt_archive_owner_created_idx
  on public.veo_prompt_archive (user_id, created_at desc);

-- In Dashboard > Authentication > Providers, enable Email.
-- The app converts its ID field to an internal email address; do not enable Anonymous sign-ins.