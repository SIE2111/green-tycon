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
