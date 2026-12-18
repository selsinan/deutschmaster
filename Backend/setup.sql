-- Run once in a new Supabase project with email confirmation enabled.
create table public.profiles (
  id uuid primary key references auth.users on delete cascade,
  nick text unique not null check (nick ~ '^[a-z0-9_]{3,24}$')
);
create function public.register_nick() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.email_confirmed_at is not null and old.email_confirmed_at is null then
    insert into public.profiles values(new.id, new.raw_user_meta_data->>'nick');
  end if;
  return new;
end $$;
create trigger confirmed after update on auth.users
for each row execute function public.register_nick();

create table public.friends (
  sender uuid references public.profiles on delete cascade default auth.uid(),
  recipient uuid references public.profiles on delete cascade,
  accepted boolean not null default false,
  primary key(sender,recipient), check(sender <> recipient)
);
create unique index friendship_pair on public.friends(least(sender,recipient), greatest(sender,recipient));
create table public.inbox (
  id uuid primary key default gen_random_uuid(),
  sender uuid not null references public.profiles on delete cascade default auth.uid(),
  recipient uuid not null references public.profiles on delete cascade,
  card jsonb not null check (
    jsonb_typeof(card)='object' and octet_length(card::text)<16000
    and card ?& array['word','tr','en','de','example','forms','chunks']
    and jsonb_typeof(card->'word')='string' and length(trim(card->>'word'))>0
    and jsonb_typeof(card->'tr')='string' and length(trim(card->>'tr'))>0
    and jsonb_typeof(card->'en')='string' and jsonb_typeof(card->'de')='string'
    and jsonb_typeof(card->'example')='string' and jsonb_typeof(card->'forms')='string'
    and jsonb_typeof(card->'chunks')='string'
  ),
  sent timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.friends enable row level security;
alter table public.inbox enable row level security;
revoke all on public.profiles, public.friends, public.inbox from anon, authenticated;
grant select on public.profiles, public.friends, public.inbox to authenticated;
grant insert(recipient), update(accepted) on public.friends to authenticated;
grant insert(recipient,card), delete on public.inbox to authenticated;
create policy handles on public.profiles for select to authenticated using (true);
grant delete on public.friends to authenticated;
drop policy if exists remove_friend on public.friends;
create policy remove_friend on public.friends for delete to authenticated
  using (auth.uid() in (sender, recipient));
create policy parties on public.friends for select to authenticated using (auth.uid() in (sender,recipient));
create policy request on public.friends for insert to authenticated with check(sender=auth.uid() and not accepted);
create policy accept on public.friends for update to authenticated using(recipient=auth.uid()) with check(accepted);
create policy receive on public.inbox for select to authenticated using(recipient=auth.uid());
create policy remove on public.inbox for delete to authenticated using(recipient=auth.uid());
create policy share on public.inbox for insert to authenticated with check (
  sender=auth.uid() and exists(select from public.friends f where f.accepted and
  ((f.sender=auth.uid() and f.recipient=inbox.recipient) or
   (f.recipient=auth.uid() and f.sender=inbox.recipient)))
);

-- Authenticated users can remove only their own profile and related data.
create function public.delete_my_account() returns void
language sql security definer set search_path = '' as $$
  delete from auth.users where id = auth.uid();
$$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
