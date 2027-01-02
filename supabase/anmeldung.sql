-- Eigene Anmeldung fuer Green Tycoon (Spielername + Passwort), getrennt von auth.users der anderen Apps.
-- Die Tabellen sind fuer anon/authenticated gesperrt; Zugriff nur ueber die Funktionen unten.
create table greentycoon.spieler (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  passwort_hash text not null,
  stadt text not null default 'Smogville',
  fehlversuche int not null default 0,
  gesperrt_bis timestamptz,
  ki_tag date,
  ki_anzahl int not null default 0,
  angelegt timestamptz not null default now()
);
create unique index spieler_name_klein on greentycoon.spieler (lower(name));
create table greentycoon.sitzungen (
  schluessel_hash text primary key,
  spieler_id uuid not null references greentycoon.spieler(id) on delete cascade,
  gueltig_bis timestamptz not null default now() + interval '90 days'
);
create index sitzungen_spieler on greentycoon.sitzungen (spieler_id);
create table greentycoon.staende (
  spieler_id uuid primary key references greentycoon.spieler(id) on delete cascade,
  spielstand text not null,
  karte text,
  saved_at double precision not null,
  version int not null default 1,
  geaendert timestamptz not null default now()
);
alter table greentycoon.spieler enable row level security;
alter table greentycoon.sitzungen enable row level security;
alter table greentycoon.staende enable row level security;
revoke all on greentycoon.spieler, greentycoon.sitzungen, greentycoon.staende from public, anon, authenticated;

create function greentycoon._wer(p_sitzung text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare v uuid;
begin
  update greentycoon.sitzungen set gueltig_bis = now() + interval '90 days'
   where schluessel_hash = encode(extensions.digest(coalesce(p_sitzung,''), 'sha256'), 'hex') and gueltig_bis > now()
   returning spieler_id into v;
  return v;
end $$;

create function greentycoon._neue_sitzung(p_id uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v_schluessel text := encode(extensions.gen_random_bytes(32), 'hex');
declare s greentycoon.spieler;
begin
  delete from greentycoon.sitzungen where spieler_id = p_id and gueltig_bis < now();
  insert into greentycoon.sitzungen (schluessel_hash, spieler_id) values (encode(extensions.digest(v_schluessel, 'sha256'), 'hex'), p_id);
  select * into s from greentycoon.spieler where id = p_id;
  return jsonb_build_object('ok', true, 'sitzung', v_schluessel, 'id', s.id, 'name', s.name, 'stadt', s.stadt, 'email', coalesce(s.email, ''));
end $$;

create function greentycoon.spiel_registrieren(p_name text, p_passwort text, p_stadt text default '') returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v_name text := btrim(coalesce(p_name, ''));
declare v_id uuid;
begin
  if v_name !~ '^[A-Za-z0-9ÄÖÜäöüß _-]{3,20}$' then return jsonb_build_object('ok', false, 'fehler', 'name'); end if;
  if length(coalesce(p_passwort,'')) < 6 or octet_length(p_passwort) > 72 then return jsonb_build_object('ok', false, 'fehler', 'passwort'); end if;
  if (select count(*) from greentycoon.spieler where angelegt > now() - interval '1 hour') >= 60 then
    return jsonb_build_object('ok', false, 'fehler', 'voll'); end if;
  insert into greentycoon.spieler (name, passwort_hash, stadt)
  values (v_name, extensions.crypt(p_passwort, extensions.gen_salt('bf', 10)), coalesce(nullif(left(btrim(p_stadt), 30), ''), 'Smogville'))
  on conflict (lower(name)) do nothing returning id into v_id;
  if v_id is null then return jsonb_build_object('ok', false, 'fehler', 'vergeben'); end if;
  return greentycoon._neue_sitzung(v_id);
end $$;

-- 5 falsche Passwoerter sperren den Namen fuer 15 Minuten
create function greentycoon.spiel_anmelden(p_name text, p_passwort text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare s greentycoon.spieler;
begin
  select * into s from greentycoon.spieler where lower(name) = lower(btrim(coalesce(p_name,''))) for update;
  if s.id is null then return jsonb_build_object('ok', false, 'fehler', 'falsch'); end if;
  if s.gesperrt_bis > now() then return jsonb_build_object('ok', false, 'fehler', 'gesperrt'); end if;
  if s.passwort_hash <> extensions.crypt(coalesce(p_passwort,''), s.passwort_hash) then
    update greentycoon.spieler set fehlversuche = case when fehlversuche >= 4 then 0 else fehlversuche + 1 end,
      gesperrt_bis = case when fehlversuche >= 4 then now() + interval '15 minutes' else null end where id = s.id;
    return jsonb_build_object('ok', false, 'fehler', 'falsch');
  end if;
  update greentycoon.spieler set fehlversuche = 0, gesperrt_bis = null where id = s.id;
  return greentycoon._neue_sitzung(s.id);
end $$;

create function greentycoon.spiel_fortsetzen(p_sitzung text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare s greentycoon.spieler;
begin
  select * into s from greentycoon.spieler where id = greentycoon._wer(p_sitzung);
  if s.id is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  return jsonb_build_object('ok', true, 'sitzung', p_sitzung, 'id', s.id, 'name', s.name, 'stadt', s.stadt);
end $$;

create function greentycoon.spiel_abmelden(p_sitzung text) returns jsonb
language plpgsql security definer set search_path = '' as $$
begin
  delete from greentycoon.sitzungen where schluessel_hash = encode(extensions.digest(coalesce(p_sitzung,''), 'sha256'), 'hex');
  return jsonb_build_object('ok', true);
end $$;

create function greentycoon.spiel_stadt(p_sitzung text, p_stadt text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
begin
  if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  update greentycoon.spieler set stadt = coalesce(nullif(left(btrim(p_stadt), 30), ''), stadt) where id = v;
  return jsonb_build_object('ok', true);
end $$;

create function greentycoon.spiel_laden(p_sitzung text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
begin
  if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  return jsonb_build_object('ok', true, 'stand', (select jsonb_build_object('spielstand', spielstand, 'karte', karte, 'saved_at', saved_at, 'version', version)
    from greentycoon.staende where spieler_id = v));
end $$;

create function greentycoon.spiel_speichern(p_sitzung text, p_spielstand text, p_karte text, p_saved_at double precision) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
begin
  if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  if length(coalesce(p_spielstand,'')) > 3000000 or length(coalesce(p_karte,'')) > 3000000 then
    return jsonb_build_object('ok', false, 'fehler', 'gross'); end if;
  insert into greentycoon.staende (spieler_id, spielstand, karte, saved_at) values (v, p_spielstand, p_karte, p_saved_at)
  on conflict (spieler_id) do update set spielstand = excluded.spielstand, karte = excluded.karte, saved_at = excluded.saved_at, geaendert = now();
  return jsonb_build_object('ok', true);
end $$;

create function greentycoon.spiel_stand_loeschen(p_sitzung text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
begin
  if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  delete from greentycoon.staende where spieler_id = v;
  return jsonb_build_object('ok', true);
end $$;

create function greentycoon.spiel_konto_loeschen(p_sitzung text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
begin
  if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  delete from greentycoon.spieler where id = v;
  return jsonb_build_object('ok', true);
end $$;

-- fuer die K.I.-Funktion: angemeldet und heute noch unter 200 Fragen
create function greentycoon.spiel_ki_erlaubt(p_sitzung text) returns boolean
language plpgsql security definer set search_path = '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
declare n int;
begin
  if v is null then return false; end if;
  if (select coalesce(sum(ki_anzahl), 0) from greentycoon.spieler where ki_tag = current_date) >= 3000 then return false; end if;
  update greentycoon.spieler set ki_anzahl = case when ki_tag = current_date then ki_anzahl + 1 else 1 end, ki_tag = current_date
   where id = v returning ki_anzahl into n;
  return n <= 200;
end $$;

revoke all on function greentycoon._wer(text), greentycoon._neue_sitzung(uuid) from public, anon, authenticated;
grant usage on schema greentycoon to anon;
do $$
declare f text;
begin
  foreach f in array array['spiel_registrieren(text,text,text)','spiel_anmelden(text,text)','spiel_fortsetzen(text)','spiel_abmelden(text)',
    'spiel_stadt(text,text)','spiel_laden(text)','spiel_speichern(text,text,text,double precision)','spiel_stand_loeschen(text)',
    'spiel_konto_loeschen(text)','spiel_ki_erlaubt(text)'] loop
    execute format('revoke all on function greentycoon.%s from public', f);
    execute format('grant execute on function greentycoon.%s to anon, authenticated', f);
  end loop;
end $$;
notify pgrst, 'reload schema';

-- 22.12.2026: E-Mail je Konto (einmalig, nur im Server). Siehe Migration greentycoon_spieler_email; spiel_registrieren hat p_email.
-- alter table greentycoon.spieler add column email text;
-- create unique index spieler_email_klein on greentycoon.spieler (lower(email)) where email is not null;
-- 24.12.2026: Spielername darf die E-Mail-Adresse sein (dann ist sie auch die E-Mail des Kontos), Anmelden mit Name
-- oder E-Mail. Siehe Migration greentycoon_name_darf_email_sein.

-- 28.12.2026: Passwort vergessen (Migration greentycoon_passwort_vergessen, seit 30.12.2026 vierstellig, 3 Versuche: greentycoon_passwort_code_vierstellig, Edge Function passwort-mail).
-- passwort_codes ist von aussen gesperrt; spiel_passwort_vorbereiten darf nur service_role aufrufen, spiel_passwort_neu auch anon.
CREATE OR REPLACE FUNCTION greentycoon.spiel_passwort_vorbereiten(p_wer text) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path TO '' AS $function$
declare s greentycoon.spieler;
declare c greentycoon.passwort_codes;
declare v_code text := lpad((('x' || encode(extensions.gen_random_bytes(6), 'hex'))::bit(48)::bigint % 10000)::text, 4, '0');
begin
  select * into s from greentycoon.spieler where lower(name) = lower(btrim(coalesce(p_wer,''))) or lower(email) = lower(btrim(coalesce(p_wer,'')))
   order by (lower(name) = lower(btrim(coalesce(p_wer,'')))) desc limit 1;
  if s.id is null or coalesce(s.email, '') = '' then return jsonb_build_object('ok', false); end if;
  insert into greentycoon.passwort_codes (spieler_id) values (s.id) on conflict do nothing;
  select * into c from greentycoon.passwort_codes where spieler_id = s.id for update;
  if c.tag = current_date and c.anzahl >= 3 then return jsonb_build_object('ok', false); end if;
  update greentycoon.passwort_codes set code_hash = extensions.crypt(v_code, extensions.gen_salt('bf', 8)),
    gueltig_bis = now() + interval '30 minutes', versuche = 0,
    anzahl = case when tag = current_date then anzahl + 1 else 1 end, tag = current_date where spieler_id = s.id;
  return jsonb_build_object('ok', true, 'email', s.email, 'name', s.name, 'code', v_code);
end $function$;
CREATE OR REPLACE FUNCTION greentycoon.spiel_passwort_neu(p_wer text, p_code text, p_passwort text) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path TO '' AS $function$
declare s greentycoon.spieler;
declare c greentycoon.passwort_codes;
begin
  if length(coalesce(p_passwort,'')) < 6 or octet_length(p_passwort) > 72 then return jsonb_build_object('ok', false, 'fehler', 'passwort'); end if;
  select * into s from greentycoon.spieler where lower(name) = lower(btrim(coalesce(p_wer,''))) or lower(email) = lower(btrim(coalesce(p_wer,'')))
   order by (lower(name) = lower(btrim(coalesce(p_wer,'')))) desc limit 1;
  if s.id is null then return jsonb_build_object('ok', false, 'fehler', 'code'); end if;
  select * into c from greentycoon.passwort_codes where spieler_id = s.id for update;
  if c.code_hash is null or c.gueltig_bis < now() or c.versuche >= 3 then return jsonb_build_object('ok', false, 'fehler', 'code'); end if;
  if c.code_hash <> extensions.crypt(btrim(coalesce(p_code,'')), c.code_hash) then
    update greentycoon.passwort_codes set versuche = versuche + 1 where spieler_id = s.id;
    return jsonb_build_object('ok', false, 'fehler', 'code');
  end if;
  update greentycoon.passwort_codes set code_hash = null where spieler_id = s.id;
  update greentycoon.spieler set passwort_hash = extensions.crypt(p_passwort, extensions.gen_salt('bf', 10)), fehlversuche = 0, gesperrt_bis = null where id = s.id;
  delete from greentycoon.sitzungen where spieler_id = s.id;
  return greentycoon._neue_sitzung(s.id);
end $function$;

-- Rangliste der Jahrzehnt-Punkte (Migration greentycoon_rangliste, 29.12.2026)
create table greentycoon.rangliste (
  spieler_id uuid not null references greentycoon.spieler(id) on delete cascade,
  dek int not null check (dek in (1980,1990,2000,2010,2020,2030)),
  punkte int not null check (punkte between -36500 and 3650),
  geaendert timestamptz not null default now(),
  primary key (spieler_id, dek)
);
create index rangliste_dek on greentycoon.rangliste (dek, punkte desc);
alter table greentycoon.rangliste enable row level security;
revoke all on greentycoon.rangliste from public, anon, authenticated;

create function greentycoon._rang_name(p_id uuid, p_name text) returns text
language sql immutable set search_path = '' as $$
  select case when p_name like '%@%' then 'Spieler ' || (1000 + (('x' || substr(md5(p_id::text), 1, 6))::bit(24)::int % 9000))::text else p_name end;
$$;

create function greentycoon.spiel_rangliste(p_sitzung text, p_punkte jsonb default '{}'::jsonb, p_dek int default 1980) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
declare k text; w jsonb; v_dek jsonb; v_ges jsonb;
begin
  if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  if jsonb_typeof(p_punkte) = 'object' then
    for k, w in select * from jsonb_each(p_punkte) loop
      if k in ('1980','1990','2000','2010','2020','2030') and jsonb_typeof(w) = 'number' then
        insert into greentycoon.rangliste (spieler_id, dek, punkte)
        values (v, k::int, greatest(-36500, least(3650, round((w #>> '{}')::numeric)))::int)
        on conflict (spieler_id, dek) do update set punkte = excluded.punkte, geaendert = now()
          where greentycoon.rangliste.punkte < excluded.punkte;
      end if;
    end loop;
  end if;
  with r as (select x.spieler_id, x.punkte, rank() over (order by x.punkte desc) platz from greentycoon.rangliste x
               join greentycoon.spieler s on s.id = x.spieler_id where x.dek = p_dek and lower(s.name) <> 'admin'),
       z as (select r.*, row_number() over (order by platz, spieler_id) nr from r)
  select coalesce(jsonb_agg(jsonb_build_object('platz', z.platz, 'name', greentycoon._rang_name(s.id, s.name), 'punkte', z.punkte, 'ich', z.spieler_id = v) order by z.nr), '[]'::jsonb)
    into v_dek from z join greentycoon.spieler s on s.id = z.spieler_id where z.nr <= 10 or z.spieler_id = v;
  with g as (select x.spieler_id, sum(x.punkte)::int punkte from greentycoon.rangliste x
               join greentycoon.spieler s on s.id = x.spieler_id where lower(s.name) <> 'admin' group by x.spieler_id),
       r as (select g.*, rank() over (order by punkte desc) platz from g),
       z as (select r.*, row_number() over (order by platz, spieler_id) nr from r)
  select coalesce(jsonb_agg(jsonb_build_object('platz', z.platz, 'name', greentycoon._rang_name(s.id, s.name), 'punkte', z.punkte, 'ich', z.spieler_id = v) order by z.nr), '[]'::jsonb)
    into v_ges from z join greentycoon.spieler s on s.id = z.spieler_id where z.nr <= 10 or z.spieler_id = v;
  return jsonb_build_object('ok', true, 'dek', v_dek, 'gesamt', v_ges);
end $$;

revoke all on function greentycoon._rang_name(uuid, text) from public, anon, authenticated;
revoke all on function greentycoon.spiel_rangliste(text, jsonb, int) from public;
grant execute on function greentycoon.spiel_rangliste(text, jsonb, int) to anon, authenticated;
notify pgrst, 'reload schema';

-- Support-Nachricht aus dem Spiel (29.12.2026): prueft die Sitzung, hoechstens 10 am Tag; nur fuer die Edge Function support-mail
alter table greentycoon.spieler add column if not exists support_tag date, add column if not exists support_anzahl int not null default 0;
create or replace function greentycoon.spiel_support_vorbereiten(p_sitzung text) returns jsonb language plpgsql security definer set search_path to '' as $$
declare s greentycoon.spieler;
begin
  select * into s from greentycoon.spieler where id = greentycoon._wer(p_sitzung) for update;
  if s.id is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  if s.support_tag is not distinct from current_date and s.support_anzahl >= 10 then
    return jsonb_build_object('ok', false, 'fehler', 'zu_viele'); end if;
  update greentycoon.spieler set support_anzahl = case when support_tag is not distinct from current_date then support_anzahl + 1 else 1 end,
    support_tag = current_date where id = s.id;
  return jsonb_build_object('ok', true, 'id', s.id, 'email', coalesce(s.email, ''), 'name', s.name);
end $$;
revoke all on function greentycoon.spiel_support_vorbereiten(text) from public, anon, authenticated;
grant execute on function greentycoon.spiel_support_vorbereiten(text) to service_role;

-- 1.1.2027: immer nur ein Geraet zur Zeit (Migration greentycoon_ein_geraet). spiel_speichern bleibt fuer alte Builds.
alter table greentycoon.spieler add column if not exists geraet text;

create function greentycoon.spiel_geraet(p_sitzung text, p_geraet text, p_nehmen boolean default false) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
declare g text;
begin
  if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  if coalesce(p_geraet, '') = '' or length(p_geraet) > 64 then return jsonb_build_object('ok', false, 'fehler', 'geraet'); end if;
  if p_nehmen then update greentycoon.spieler set geraet = p_geraet where id = v; end if;
  select geraet into g from greentycoon.spieler where id = v;
  return jsonb_build_object('ok', true, 'aktiv', g is null or g = p_geraet);
end $$;

create function greentycoon.spiel_sichern(p_sitzung text, p_spielstand text, p_karte text, p_saved_at double precision, p_geraet text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
declare g text;
begin
  if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  select geraet into g from greentycoon.spieler where id = v for update;
  if g is not null and g is distinct from p_geraet then return jsonb_build_object('ok', false, 'fehler', 'woanders'); end if;
  if length(coalesce(p_spielstand,'')) > 3000000 or length(coalesce(p_karte,'')) > 3000000 then
    return jsonb_build_object('ok', false, 'fehler', 'gross'); end if;
  insert into greentycoon.staende (spieler_id, spielstand, karte, saved_at) values (v, p_spielstand, p_karte, p_saved_at)
  on conflict (spieler_id) do update set spielstand = excluded.spielstand, karte = excluded.karte, saved_at = excluded.saved_at, geaendert = now();
  return jsonb_build_object('ok', true);
end $$;

revoke all on function greentycoon.spiel_geraet(text, text, boolean) from public;
revoke all on function greentycoon.spiel_sichern(text, text, text, double precision, text) from public;
grant execute on function greentycoon.spiel_geraet(text, text, boolean) to anon, authenticated;
grant execute on function greentycoon.spiel_sichern(text, text, text, double precision, text) to anon, authenticated;
notify pgrst, 'reload schema';

-- 2.1.2027 (Migration greentycoon_stand_schutz): Ein alter Web-Tab hat mit spiel_speichern einen neueren Stand
-- ueberschrieben. Alte Fassungen speichern nicht mehr, und vor jedem Ueberschreiben oder Loeschen bleibt der alte Stand.
alter table greentycoon.staende_sicherung add column if not exists auto boolean not null default false;

create or replace function greentycoon.spiel_speichern(p_sitzung text, p_spielstand text, p_karte text, p_saved_at double precision)
returns jsonb language plpgsql security definer set search_path to '' as $$
begin
  return jsonb_build_object('ok', false, 'fehler', 'alte Fassung, bitte Seite neu laden');
end $$;

create or replace function greentycoon._stand_merken() returns trigger language plpgsql security definer set search_path to '' as $$
begin
  if tg_op = 'DELETE' and not exists (select 1 from greentycoon.spieler where id = old.spieler_id) then return old; end if;
  if tg_op = 'DELETE' or not exists (select 1 from greentycoon.staende_sicherung s
      where s.spieler_id = old.spieler_id and s.auto and s.gesichert > now() - interval '10 minutes') then
    insert into greentycoon.staende_sicherung (spieler_id, spielstand, karte, saved_at, version, gesichert, auto)
    values (old.spieler_id, old.spielstand, old.karte, old.saved_at, old.version, now(), true);
    -- behalten: die letzten 24 und 14 Tage lang den ersten jedes Tages
    delete from greentycoon.staende_sicherung d where d.spieler_id = old.spieler_id and d.auto
      and d.id not in (select id from greentycoon.staende_sicherung where spieler_id = old.spieler_id and auto order by id desc limit 24)
      and d.id not in (select min(id) from greentycoon.staende_sicherung where spieler_id = old.spieler_id and auto and gesichert > now() - interval '14 days' group by gesichert::date);
  end if;
  if tg_op = 'DELETE' then return old; end if;
  return new;
end $$;
revoke all on function greentycoon._stand_merken() from public;

drop trigger if exists stand_merken on greentycoon.staende;
create trigger stand_merken before update or delete on greentycoon.staende for each row execute function greentycoon._stand_merken();
