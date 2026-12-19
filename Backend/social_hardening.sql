-- Apply last, after friends.sql and account_privacy.sql. No data backfill.
begin;
set local lock_timeout = '3s';

-- This is an auth trigger, never a client RPC. The trigger remains installed.
revoke execute on function public.register_nick() from public, anon, authenticated;

-- Cover reverse lookups and cascades that cannot use a leading primary key column.
create index if not exists blocks_target on public.blocks(target);
create index if not exists card_reports_sender on public.card_reports(sender);
create index if not exists inbox_sender on public.inbox(sender);

-- Cache the caller ID per statement. Keep the existing roles, operations,
-- per-row relationship checks and restrictive block policies intact.
alter policy own_blocks on public.blocks using (owner = (select auth.uid()));
alter policy parties on public.friends using ((select auth.uid()) in (sender, recipient));
alter policy remove_friend on public.friends using ((select auth.uid()) in (sender, recipient));
alter policy request on public.friends
  with check (sender = (select auth.uid()) and not accepted);
alter policy accept on public.friends using (recipient = (select auth.uid())) with check (accepted);
alter policy receive on public.inbox using (recipient = (select auth.uid()));
alter policy remove on public.inbox using (recipient = (select auth.uid()));
alter policy share on public.inbox with check (
  sender = (select auth.uid()) and exists (
    select from public.friends f where f.accepted and
      ((f.sender = (select auth.uid()) and f.recipient = inbox.recipient) or
       (f.recipient = (select auth.uid()) and f.sender = inbox.recipient))
  )
);
alter policy handles on public.profiles using (
  id = (select auth.uid())
  or exists (select from public.friends f where profiles.id in (f.sender, f.recipient))
  or exists (select from public.inbox i where i.sender = profiles.id)
  or exists (select from public.blocks b where b.target = profiles.id)
);
commit;
