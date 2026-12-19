-- Disposable PostgreSQL only. Run after social_hardening.sql.
begin;
do $$
begin
  assert not has_function_privilege('anon','public.register_nick()','execute');
  assert not has_function_privilege('authenticated','public.register_nick()','execute');
  assert not exists (
    select from pg_proc p where p.pronamespace = 'public'::regnamespace and p.prosecdef
      and has_function_privilege('anon',p.oid,'execute')
  );
end $$;

insert into auth.users(id,raw_user_meta_data) values
 ('22000000-0000-0000-0000-000000000001','{"nick":"hardening_a"}'),
 ('22000000-0000-0000-0000-000000000002','{"nick":"hardening_b"}'),
 ('22000000-0000-0000-0000-000000000003','{"nick":"hardening_c"}');
update auth.users set email_confirmed_at=now() where id::text like '22000000-%';
set local role authenticated;
do $$
declare
  a uuid := '22000000-0000-0000-0000-000000000001';
  b uuid := '22000000-0000-0000-0000-000000000002';
  c uuid := '22000000-0000-0000-0000-000000000003';
  sample jsonb := '{"word":"der Apfel","tr":"elma","de":"","en":"","example":"","forms":"","chunks":""}';
begin
  perform set_config('request.jwt.claim.sub',a::text,true);
  assert (select count(*)=1 from public.profiles where id=a and nick='hardening_a');
  insert into public.friends(recipient) values (b);
  update public.friends set accepted=true;
  assert not found;
  begin
    insert into public.inbox(recipient,card) values (b,sample);
    raise exception 'Unaccepted friends must not share';
  exception when insufficient_privilege then null; end;
  perform set_config('request.jwt.claim.sub',b::text,true);
  update public.friends set accepted=true where sender=a;
  assert found;
  insert into public.inbox(recipient,card) values (a,sample);
  perform set_config('request.jwt.claim.sub',c::text,true);
  assert (select count(*)=1 from public.profiles);
  assert not exists (select from public.inbox);
  delete from public.friends;
  assert not found;
  perform set_config('request.jwt.claim.sub',a::text,true);
  insert into public.inbox(recipient,card) values (b,sample);
  delete from public.inbox where sender=b;
  assert found;
  delete from public.friends where recipient=b;
  assert found;
  begin
    insert into public.inbox(recipient,card) values (b,sample);
    raise exception 'Removed friends must not share';
  exception when insufficient_privilege then null; end;
end $$;
rollback;
