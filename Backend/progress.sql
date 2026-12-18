-- Run after setup.sql. Existing accounts and social data stay intact.
begin;
create table if not exists public.study_progress (
  owner uuid primary key references auth.users(id) on delete cascade,
  revision uuid not null,
  payload text not null check (octet_length(payload) between 1 and 4194304),
  updated_at timestamptz not null default now()
);
alter table public.study_progress enable row level security;
revoke all on public.study_progress from public, anon, authenticated;
grant select on public.study_progress to authenticated;
drop policy if exists own_progress on public.study_progress;
create policy own_progress on public.study_progress for select to authenticated
  using (owner = (select auth.uid()));

-- Only the caller's row can change. A stale revision must be merged before retrying.
create or replace function public.save_progress(expected uuid, next_id uuid, contents text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null or next_id is null or next_id = expected then
    raise exception 'Invalid progress request';
  end if;
  if expected is null then
    insert into public.study_progress(owner, revision, payload)
    values (uid, next_id, contents) on conflict (owner) do nothing;
  else
    update public.study_progress set revision = next_id, payload = contents, updated_at = now()
      where owner = uid and revision = expected;
  end if;
  return found;
end $$;
revoke all on function public.save_progress(uuid,uuid,text) from public,anon;
grant execute on function public.save_progress(uuid,uuid,text) to authenticated;
commit;
