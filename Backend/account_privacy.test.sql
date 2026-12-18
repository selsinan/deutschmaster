insert into auth.users(id,raw_user_meta_data) values
 ('00000000-0000-0000-0000-000000000001','{"nick":"alice"}'),
 ('00000000-0000-0000-0000-000000000002','{"nick":"bob"}'),
 ('00000000-0000-0000-0000-000000000003','{"nick":"bob"}');
update auth.users set email_confirmed_at=now() where id::text like '%2';
update auth.users set email_confirmed_at=now();
do $$begin assert (select count(distinct nick)=3 from public.profiles); end$$;
set role authenticated;
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
do $$begin
  assert (select count(*)=1 from public.profiles);
  assert (select count(*)=0 from public.find_profile('b%'));
  assert not has_table_privilege('public.card_reports','select');
end$$;
insert into public.friends(recipient) select id from public.find_profile('bob');
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000002';
update public.friends set accepted=true;
insert into public.inbox(recipient,card) select id,'{"word":"das Brot","tr":"ekmek","de":"","en":"","example":"","forms":"","chunks":""}' from public.profiles where nick='alice';
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
select public.report_card(id) from public.inbox;
select public.block_person(id) from public.find_profile('bob');
do $$begin
  assert (select count(*)=0 from public.inbox);
  assert (select count(*)=0 from public.friends);
  assert (select count(*)=1 from public.blocks);
end$$;
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000002';
do $$begin
  assert (select count(*)=0 from public.blocks);
  assert (select count(*)=0 from public.find_profile('alice'));
  begin
    insert into public.friends(recipient) values('00000000-0000-0000-0000-000000000001');
    raise exception 'blocked request accepted';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.report_card(gen_random_uuid());
    raise exception 'foreign report accepted';
  exception when insufficient_privilege then null;
  end;
end$$;
reset role;
do $$begin assert (select count(*)=1 from public.card_reports); end$$;
