-- Run only against the disposable auth fixture after social_signin.sql.
begin;
do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  previous text;
begin
  insert into auth.users(id,email_confirmed_at,raw_user_meta_data)
    values (a, now(), '{"name":"Test","email":"example@example.invalid"}'),
           (b, null, '{"nick":"member_b"}');
  select nick into strict previous from public.profiles where id=a;
  assert previous ~ '^user_[0-9a-f]{16}$';
  assert not exists(select from public.profiles where id=b);
  update auth.users set email_confirmed_at=now() where id=b;
  assert (select nick='member_b' from public.profiles where id=b);
  insert into auth.users(id,email_confirmed_at,raw_user_meta_data)
    values (c,now(),'{"nick":"member_b"}');
  assert (select nick<>previous and nick<>'member_b' from public.profiles where id=c);
  update auth.users set raw_user_meta_data='{"nick":"replacement"}' where id=a;
  assert (select nick=previous from public.profiles where id=a);
  assert not has_function_privilege('authenticated','public.register_nick()','execute');
end $$;
rollback;
