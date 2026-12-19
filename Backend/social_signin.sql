-- Apply after account_privacy.sql and social_hardening.sql. No changes to existing rows.
-- A social identity may arrive already confirmed, without a later confirmation UPDATE.
-- Reuse the collision-safe nickname trigger, never a provider's name or email as the handle.
begin;
set local lock_timeout = '3s';
create or replace trigger mitkarte_confirmed_on_insert
  after insert on auth.users
  for each row when (new.email_confirmed_at is not null)
  execute function public.register_nick();
commit;
