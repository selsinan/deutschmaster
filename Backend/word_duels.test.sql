-- Run only against a disposable cluster after check, setup, friends, account_privacy and word_duels.
begin;
insert into auth.users(id,raw_user_meta_data) values
 ('11000000-0000-0000-0000-000000000001','{"nick":"duel_a"}'),
 ('11000000-0000-0000-0000-000000000002','{"nick":"duel_b"}'),
 ('11000000-0000-0000-0000-000000000003','{"nick":"duel_c"}');
update auth.users set email_confirmed_at=now() where id::text like '11000000-%';
set local role authenticated;

do $$
declare
  a uuid := '11000000-0000-0000-0000-000000000001';
  b uuid := '11000000-0000-0000-0000-000000000002';
  c uuid := '11000000-0000-0000-0000-000000000003';
  g jsonb;
  game_id uuid;
  answer text;
begin
  assert not has_table_privilege('public.word_duels','select');
  assert not has_table_privilege('public.word_duels','update');
  assert not has_function_privilege('anon','public.word_duel(text,uuid,uuid,integer,text)','execute');
  perform set_config('request.jwt.claim.sub',a::text,true);
  insert into public.friends(recipient) values (b);
  begin
    perform public.word_duel('invite',b);
    raise exception 'unaccepted friendship';
  exception when insufficient_privilege then null; end;
  perform set_config('request.jwt.claim.sub',b::text,true);
  update public.friends set accepted=true where sender=a;
  g := public.word_duel('invite',a)->0;
  game_id := (g->>'id')::uuid;
  assert jsonb_array_length(g->'boards')=3;
  assert (g->>'host')::uuid=b and not (g->>'accepted')::boolean;
  begin
    perform public.word_duel('accept',null,game_id);
    raise exception 'host cannot accept';
  exception when sqlstate 'MD001' then null; end;
  perform set_config('request.jwt.claim.sub',c::text,true);
  assert public.word_duel()='[]'::jsonb;
  begin
    perform public.word_duel('cancel',null,game_id);
    raise exception 'third party cannot change a match';
  exception when sqlstate 'MD001' then null; end;
  perform set_config('request.jwt.claim.sub',a::text,true);
  begin
    perform public.word_duel('invite',b);
    raise exception 'duplicate match';
  exception when sqlstate 'MD001' then null; end;
  g := public.word_duel('accept',null,game_id)->0;
  assert (g->>'accepted')::boolean;
  begin
    perform public.word_duel('pass',null,game_id,0);
    raise exception 'wrong turn';
  exception when sqlstate 'MD001' then null; end;
  perform set_config('request.jwt.claim.sub',b::text,true);
  begin
    perform public.word_duel('play',null,game_id,0,'xxx');
    raise exception 'invalid word';
  exception when sqlstate 'MD002' then null; end;
  for i in 0..5 loop
    perform set_config('request.jwt.claim.sub',(case when i%2=0 then b else a end)::text,true);
    if i=1 then
      begin
        perform public.word_duel('play',null,game_id,1,answer);
        raise exception 'same word twice';
      exception when sqlstate 'MD002' then null; end;
    end if;
    answer := g->'boards'->(i/2)->'answers'->>(i%2);
    g := public.word_duel(case when i=3 then 'pass' else 'play' end,null,game_id,i,answer)->0;
    assert jsonb_array_length(g->'plays')=i+1;
    assert g->'plays'->>i=case when i=3 then '' else answer end;
    begin
      perform public.word_duel('play',null,game_id,i,answer);
      raise exception 'stale turn';
    exception when sqlstate 'MD001' then null; end;
  end loop;
  assert jsonb_array_length(public.word_duel('invite',b))=2;
  select (x->>'id')::uuid into game_id from jsonb_array_elements(public.word_duel()) x
    where not (x->>'accepted')::boolean;
  assert jsonb_array_length(public.word_duel('cancel',null,game_id))=1;
  -- An accepted game cannot be deleted by a late cancellation of its original invite.
  select (x->>'id')::uuid into game_id from jsonb_array_elements(public.word_duel('invite',b)) x
    where not (x->>'accepted')::boolean;
  perform set_config('request.jwt.claim.sub',b::text,true);
  perform public.word_duel('accept',null,game_id);
  begin
    perform public.word_duel('cancel',null,game_id,0);
    raise exception 'stale invitation cancellation';
  exception when sqlstate 'MD001' then null; end;
  assert jsonb_array_length(public.word_duel('resign',null,game_id,0))=1;
  -- Completing a second match retires only the previous result, even if the inviter changed.
  perform set_config('request.jwt.claim.sub',a::text,true);
  select (x->>'id')::uuid into game_id from jsonb_array_elements(public.word_duel('invite',b)) x
    where not (x->>'accepted')::boolean;
  perform set_config('request.jwt.claim.sub',b::text,true);
  perform public.word_duel('accept',null,game_id);
  for i in 0..5 loop
    perform set_config('request.jwt.claim.sub',(case when i%2=0 then a else b end)::text,true);
    perform public.word_duel('pass',null,game_id,i);
  end loop;
  assert jsonb_array_length(public.word_duel())=1;
  assert (public.word_duel()->0->>'id')::uuid=game_id;
  perform set_config('request.jwt.claim.sub',a::text,true);
  perform public.word_duel('invite',b);
  perform public.block_person(b);
  assert public.word_duel()='[]'::jsonb;
  perform set_config('request.jwt.claim.sub',b::text,true);
  assert public.word_duel()='[]'::jsonb;
end $$;
reset role;
do $$begin assert not exists(select from public.word_duels where sender::text like '11000000-%'); end$$;
rollback;
