-- Apply after account_privacy.sql. Only the RPC can write a move.
begin;
create table if not exists public.word_duels (
  id uuid primary key default gen_random_uuid(),
  sender uuid not null,
  recipient uuid not null,
  foreign key(sender,recipient) references public.friends(sender,recipient) on delete cascade,
  host uuid not null,
  guest uuid not null,
  check (host <> guest and host in (sender,recipient) and guest in (sender,recipient)),
  accepted boolean not null default false,
  boards jsonb not null check (jsonb_array_length(boards)=3),
  plays text[] not null default '{}' check (cardinality(plays)<=6),
  updated_at timestamptz not null default now()
);
-- Keep at most the current match and the previous result per friendship.
create unique index if not exists word_duels_pair on public.word_duels
  (sender,recipient,(cardinality(plays)=6));
create index if not exists word_duels_host on public.word_duels(host);
create index if not exists word_duels_guest on public.word_duels(guest);
alter table public.word_duels enable row level security;
revoke all on public.word_duels from public, anon, authenticated;

-- These packs use MitKarte's own card IDs without articles. The app supplies localized clues.
-- Each rack has ten tiles. Words are lowercased in German, including umlauts.
create or replace function public.word_duel(
  p_action text default 'list', p_peer uuid default null, p_id uuid default null,
  p_ply integer default null, p_word text default null
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  peer uuid;
  f public.friends%rowtype;
  g public.word_duels%rowtype;
  packs jsonb;
  ply integer;
begin
  if me is null then raise insufficient_privilege; end if;
  if p_action = 'invite' then
    select * into f from public.friends where accepted and
      ((sender=me and recipient=p_peer) or (sender=p_peer and recipient=me)) for update;
    if not found or public.is_blocked(p_peer) then raise insufficient_privilege; end if;
    select jsonb_agg(jsonb_build_object('letters',letters,'answers',string_to_array(words,' ')))
      into packs from (
        select * from (values
          ('lscneuebhg', 'schule buchen gehen lesen sehen geben buch beleg bus'),
          ('raengefhlp', 'apfel nagel gehen frage helfen fahren fragen'),
          ('mcurfitash', 'strich sturm tisch haus frist firma'),
          ('nretiesszm', 'miete reise termin zeit essen'),
          ('pfrbekatgi', 'beitrag frage brief karte paket'),
          ('nwruhnecog', 'wohnung woche wohnen rechnung'),
          ('naictrwesh', 'tasche strich nachweis tisch warten'),
          ('uemachnneb', 'abnehmen buchen machen nehmen buch'),
          ('bnenlreegi', 'belegen lernen bringen geben beleg'),
          ('eanfullpko', 'apfel kaufen kopf unfall'),
          ('gbhzeaeunl', 'bezahlen nagel gehen geben beleg zug'),
          ('phrabnausc', 'nachbar anspruch haus buch bus'),
          ('srkhchctiü', 'strich schicht tisch stück'),
          ('bepsherinc', 'reise schreiben sprechen sehen'),
          ('ebeürhabgn', 'gebühr übergabe gehen geben'),
          ('eabeingtor', 'beitrag angebot arbeiten geben'),
          ('ebngalehsa', 'nagel gehen lesen sehen geben absagen beleg'),
          ('eebnllsuhc', 'schule buchen lesen schnell sehen buch bus')
        ) as rack(letters,words) order by random() limit 3
      ) chosen;
    insert into public.word_duels(sender,recipient,host,guest,boards)
      values(f.sender,f.recipient,me,p_peer,packs) on conflict do nothing;
    if not found then raise sqlstate 'MD001'; end if;
  elsif p_action in ('accept','cancel','resign','play','pass') then
    select * into g from public.word_duels where id=p_id and me in(host,guest) for update;
    if not found then raise sqlstate 'MD001'; end if;
    peer := case when me=g.host then g.guest else g.host end;
    if public.is_blocked(peer) or not exists(select 1 from public.friends where
       sender=g.sender and recipient=g.recipient and accepted) then raise insufficient_privilege; end if;
    ply := cardinality(g.plays);
    if p_action='accept' and not g.accepted and me=g.guest then
      update public.word_duels set accepted=true,updated_at=now() where id=g.id;
    elsif p_action='cancel' and not g.accepted then
      delete from public.word_duels where id=g.id;
    elsif not g.accepted or ply>=6 or p_ply is distinct from ply then
      raise sqlstate 'MD001';
    elsif p_action='resign' then
      delete from public.word_duels where id=g.id;
    elsif p_action in ('play','pass') then
      if me <> (case when ply%2=0 then g.host else g.guest end) then
        raise sqlstate 'MD001';
      end if;
      if p_action='pass' then
        p_word := '';
      elsif p_word is null or not (g.boards->(ply/2)->'answers' ? p_word)
        or (ply%2=1 and g.plays[ply]=p_word) then
        raise sqlstate 'MD002';
      end if;
      if ply=5 then
        delete from public.word_duels where sender=g.sender and recipient=g.recipient
          and cardinality(plays)=6;
      end if;
      update public.word_duels set plays=array_append(plays,p_word), updated_at=now() where id=g.id;
    else
      raise sqlstate 'MD001';
    end if;
  elsif p_action is distinct from 'list' then
    raise invalid_parameter_value;
  end if;
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'id',d.id,'host',d.host,'guest',d.guest,'accepted',d.accepted,
      'boards',d.boards,'plays',d.plays) order by d.updated_at desc),'[]'::jsonb)
    from public.word_duels d join public.friends fr using(sender,recipient)
    where me in (d.host,d.guest) and fr.accepted and
      not public.is_blocked(case when me=d.host then d.guest else d.host end)
  );
end $$;
revoke all on function public.word_duel(text,uuid,uuid,integer,text) from public,anon;
grant execute on function public.word_duel(text,uuid,uuid,integer,text) to authenticated;
commit;
