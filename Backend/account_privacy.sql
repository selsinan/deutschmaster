-- Apply after setup.sql and friends.sql. Deploy clients supporting find_profile first.
begin;
create index if not exists inbox_recipient_sent on public.inbox(recipient,sent desc);
create index if not exists friends_recipient on public.friends(recipient);

-- Confirmation must also work if another account claimed the nickname while mail was in transit.
create or replace function public.register_nick() returns trigger
language plpgsql security definer set search_path = '' as $$
declare candidate text := new.raw_user_meta_data->>'nick';
begin
  if new.email_confirmed_at is not null and old.email_confirmed_at is null then
    if candidate ~ '^[a-z0-9_]{3,24}$' then
      insert into public.profiles(id,nick) values(new.id,candidate) on conflict do nothing;
    end if;
    while not exists(select from public.profiles where id=new.id) loop
      insert into public.profiles(id,nick) values(new.id,'user_' || left(replace(gen_random_uuid()::text,'-',''),16))
        on conflict do nothing;
    end loop;
  end if;
  return new;
end $$;

create table if not exists public.blocks (
  owner uuid references public.profiles on delete cascade default auth.uid(),
  target uuid references public.profiles on delete cascade,
  primary key(owner,target), check(owner <> target)
);
create table if not exists public.card_reports (
  reporter uuid references public.profiles on delete cascade,
  message uuid not null,
  sender uuid not null references public.profiles on delete cascade,
  card jsonb not null, created_at timestamptz not null default now(),
  primary key(reporter,message)
);
alter table public.blocks enable row level security;
alter table public.card_reports enable row level security;
revoke all on public.blocks, public.card_reports from public, anon, authenticated;
grant select, delete on public.blocks to authenticated;
drop policy if exists own_blocks on public.blocks;
create policy own_blocks on public.blocks to authenticated using (owner=auth.uid());

create or replace function public.is_blocked(other uuid) returns boolean
language sql stable security definer set search_path='' as $$
  select exists(select from public.blocks where (owner=auth.uid() and target=other)
    or (owner=other and target=auth.uid()))
$$;
create or replace function public.block_person(other uuid) returns void
language plpgsql security definer set search_path='' as $$
begin
  insert into public.blocks(owner,target) values(auth.uid(),other) on conflict do nothing;
  delete from public.friends where (sender=auth.uid() and recipient=other)
    or (sender=other and recipient=auth.uid());
end $$;
create or replace function public.report_card(item uuid) returns void
language plpgsql security definer set search_path='' as $$
begin
  if not exists(select from public.inbox where id=item and recipient=auth.uid()) then
    raise insufficient_privilege;
  end if;
  insert into public.card_reports(reporter,message,sender,card)
    select recipient,id,sender,card from public.inbox where id=item and recipient=auth.uid()
    on conflict do nothing;
end $$;
create or replace function public.find_profile(handle text) returns table(id uuid,nick text)
language sql stable security definer set search_path='' as $$
  select p.id,p.nick from public.profiles p where p.nick=handle
    and auth.uid() is not null and not public.is_blocked(p.id)
$$;
revoke all on function public.is_blocked(uuid), public.block_person(uuid),
  public.report_card(uuid), public.find_profile(text) from public, anon;
grant execute on function public.is_blocked(uuid), public.block_person(uuid),
  public.report_card(uuid), public.find_profile(text) to authenticated;

drop policy if exists safe_request on public.friends;
create policy safe_request on public.friends as restrictive for insert to authenticated
  with check(not public.is_blocked(recipient));
drop policy if exists safe_share on public.inbox;
create policy safe_share on public.inbox as restrictive for insert to authenticated
  with check(not public.is_blocked(recipient));
drop policy if exists safe_receive on public.inbox;
create policy safe_receive on public.inbox as restrictive for select to authenticated
  using(not public.is_blocked(sender));
drop policy if exists handles on public.profiles;
create policy handles on public.profiles for select to authenticated using(
  id=auth.uid() or exists(select from public.friends f where profiles.id in(f.sender,f.recipient))
  or exists(select from public.inbox i where i.sender=profiles.id)
  or exists(select from public.blocks b where b.target=profiles.id)
);
commit;
