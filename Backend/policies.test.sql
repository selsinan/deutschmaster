insert into auth.users(id,raw_user_meta_data) values
 ('00000000-0000-0000-0000-000000000001','{"nick":"alice"}'),
 ('00000000-0000-0000-0000-000000000002','{"nick":"bob"}'),
 ('00000000-0000-0000-0000-000000000003','{"nick":"eve"}');
do $$begin assert (select count(*)=0 from public.profiles); end$$;
update auth.users set email_confirmed_at=now();
set role authenticated;
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
insert into public.friends(recipient) select id from public.profiles where nick='bob';
update public.friends set accepted=true;
do $$begin
  assert (select count(*)=1 from public.friends where not accepted);
  begin
    insert into public.inbox(recipient,card) select id,'{"word":"das Brot","tr":"ekmek","de":"","en":"","example":"","forms":"","chunks":""}' from public.profiles where nick='bob';
    raise exception 'Unaccepted friends must not share';
  exception when insufficient_privilege then null;
  end;
end$$;
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000002';
update public.friends set accepted=true;
insert into public.inbox(recipient,card) select id,'{"word":"das Brot","tr":"ekmek","de":"","en":"","example":"","forms":"","chunks":""}' from public.profiles where nick='alice';
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000003';
delete from public.friends;
do $$begin
  assert (select count(*)=0 from public.inbox);
  assert (select count(*)=0 from public.friends);
end$$;
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
do $$begin assert (select count(*)=1 from public.inbox); end$$;
delete from public.inbox;
do $$begin assert (select count(*)=0 from public.inbox); end$$;
do $$begin assert (select count(*)=1 from public.friends); end$$;
delete from public.friends;
do $$begin
  assert (select count(*)=0 from public.friends);
  begin
    insert into public.inbox(recipient,card) select id,'{"word":"das Brot","tr":"ekmek","de":"","en":"","example":"","forms":"","chunks":""}' from public.profiles where nick='bob';
    raise exception 'Removed friends must not share';
  exception when insufficient_privilege then null;
  end;
end$$;
insert into public.friends(recipient) select id from public.profiles where nick='bob';
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000002';
delete from public.friends where not accepted;
do $$begin assert (select count(*)=0 from public.friends); end$$;
set request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
insert into public.friends(recipient) select id from public.profiles where nick='bob';
select public.delete_my_account();
do $$begin
  assert (select count(*)=2 from public.profiles);
  assert (select count(*)=0 from public.friends);
end$$;
