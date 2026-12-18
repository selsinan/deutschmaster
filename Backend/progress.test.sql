-- Disposable test fixture only, after check.sql, setup.sql, progress.sql.
insert into auth.users(id) values ('00000000-0000-0000-0000-000000000101'),('00000000-0000-0000-0000-000000000102');
set role anon;
do $$begin
  assert not has_table_privilege('public.study_progress','SELECT');
  assert not has_function_privilege('public.save_progress(uuid,uuid,text)','EXECUTE');
end$$;
set role authenticated;
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000101';
do $$declare a uuid := gen_random_uuid(); b uuid := gen_random_uuid();
begin
  assert not has_table_privilege('public.study_progress','UPDATE');
  assert public.save_progress(null,a,'mine');
  assert not public.save_progress(null,b,'duplicate');
  assert public.save_progress(a,b,'new');
  assert not public.save_progress(a,gen_random_uuid(),'stale');
  assert (select payload='new' from public.study_progress);
  perform set_config('request.jwt.claim.sub','00000000-0000-0000-0000-000000000102',false);
  assert (select count(*)=0 from public.study_progress);
  assert not public.save_progress(b,a,'other');
  assert public.save_progress(null,a,'own');
  assert (select count(*)=1 from public.study_progress);
  perform public.delete_my_account();
  assert (select count(*)=0 from public.study_progress);
end$$;
reset role;
