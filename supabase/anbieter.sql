-- Anmelden mit Apple und Google (Wunsch des Nutzers 29.12.2026), neben Spielername und Passwort. Eigene Tabellen, nicht Supabase Auth.
-- Alles nur fuer den Server (service_role, Edge Function anbieter-login). Ablauf: start -> Browser -> zurueck -> abholen.
-- Der Code kommt nur ueber den Browser des Spielers zurueck und gilt nur zusammen mit dem Geheimnis im Spiel, das ihn angefordert hat.
create table greentycoon.anbieter (
  anbieter text not null check (anbieter in ('apple','google')),
  sub text not null,
  spieler_id uuid not null references greentycoon.spieler(id) on delete cascade,
  auffrisch text,   -- nur Apple: noetig, um beim Loeschen des Kontos die Verbindung bei Apple zu beenden
  seit timestamptz not null default now(),
  primary key (anbieter, sub),
  unique (spieler_id, anbieter)
);
create table greentycoon.anbieter_vorgang (
  id uuid primary key default gen_random_uuid(),
  state_hash text unique,          -- leer, sobald der Rueckweg benutzt ist
  geheim_hash text not null,
  anbieter text not null check (anbieter in ('apple','google')),
  ziel text not null check (ziel in ('app','web')),
  nonce text not null,
  spieler_id uuid references greentycoon.spieler(id) on delete cascade,   -- gesetzt: bestehendes Konto verknuepfen
  code_hash text unique,
  sub text, email text, auffrisch text,
  gueltig_bis timestamptz not null default now() + interval '15 minutes'
);
alter table greentycoon.anbieter enable row level security;
alter table greentycoon.anbieter_vorgang enable row level security;
revoke all on greentycoon.anbieter, greentycoon.anbieter_vorgang from public, anon, authenticated;

create function greentycoon.anbieter_start(p_state_hash text, p_geheim_hash text, p_anbieter text, p_ziel text, p_nonce text, p_sitzung text) returns jsonb
language plpgsql security definer set search_path to '' as $$
declare v uuid;
begin
  delete from greentycoon.anbieter_vorgang where gueltig_bis < now();
  if (select count(*) from greentycoon.anbieter_vorgang) >= 500 then return jsonb_build_object('ok', false, 'fehler', 'voll'); end if;
  if coalesce(p_sitzung, '') <> '' then
    v := greentycoon._wer(p_sitzung);
    if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  end if;
  insert into greentycoon.anbieter_vorgang (state_hash, geheim_hash, anbieter, ziel, nonce, spieler_id) values (p_state_hash, p_geheim_hash, p_anbieter, p_ziel, p_nonce, v);
  return jsonb_build_object('ok', true);
end $$;

create function greentycoon.anbieter_zurueck(p_state_hash text) returns jsonb   -- jeder Rueckweg gilt genau einmal
language plpgsql security definer set search_path to '' as $$
declare r greentycoon.anbieter_vorgang;
begin
  update greentycoon.anbieter_vorgang set state_hash = null where state_hash = p_state_hash and gueltig_bis > now() returning * into r;
  if r.id is null then return jsonb_build_object('ok', false); end if;
  return jsonb_build_object('ok', true, 'id', r.id, 'anbieter', r.anbieter, 'ziel', r.ziel, 'nonce', r.nonce);
end $$;

create function greentycoon.anbieter_fertig(p_id uuid, p_code_hash text, p_sub text, p_email text, p_auffrisch text) returns jsonb
language plpgsql security definer set search_path to '' as $$
begin
  update greentycoon.anbieter_vorgang set code_hash = p_code_hash, sub = p_sub, email = nullif(lower(btrim(p_email)), ''), auffrisch = p_auffrisch
   where id = p_id and sub is null and gueltig_bis > now();
  return jsonb_build_object('ok', found);
end $$;

create function greentycoon.anbieter_abholen(p_code_hash text, p_geheim_hash text, p_name text, p_stadt text) returns jsonb
language plpgsql security definer set search_path to '' as $$
declare r greentycoon.anbieter_vorgang;
declare v uuid;
declare v_name text := btrim(coalesce(p_name, ''));
begin
  select * into r from greentycoon.anbieter_vorgang where code_hash = p_code_hash and geheim_hash = p_geheim_hash and gueltig_bis > now() for update;
  if r.id is null then return jsonb_build_object('ok', false, 'fehler', 'anbieter_abgelaufen'); end if;
  select spieler_id into v from greentycoon.anbieter where anbieter = r.anbieter and sub = r.sub;
  if r.spieler_id is not null then   -- mit dem angemeldeten Konto verknuepfen
    delete from greentycoon.anbieter_vorgang where id = r.id;
    if v is not null and v <> r.spieler_id then return jsonb_build_object('ok', false, 'fehler', 'anbieter_vergeben'); end if;
    insert into greentycoon.anbieter (anbieter, sub, spieler_id, auffrisch) values (r.anbieter, r.sub, r.spieler_id, r.auffrisch)
      on conflict (spieler_id, anbieter) do update set sub = excluded.sub, auffrisch = coalesce(excluded.auffrisch, greentycoon.anbieter.auffrisch), seit = now();
    return jsonb_build_object('ok', true, 'verknuepft', r.anbieter);
  end if;
  if v is null then
    -- Eine gleiche E-Mail verbindet nie von selbst: E-Mails von Passwort-Konten sind nicht geprueft
    if r.email is not null and exists (select 1 from greentycoon.spieler where lower(email) = r.email) then
      delete from greentycoon.anbieter_vorgang where id = r.id;
      return jsonb_build_object('ok', false, 'fehler', 'anbieter_email'); end if;
    if v_name = '' then return jsonb_build_object('ok', false, 'fehler', 'neu'); end if;
    if v_name !~ '^[A-Za-z0-9ÄÖÜäöüß _-]{3,20}$' then return jsonb_build_object('ok', false, 'fehler', 'name'); end if;
    if (select count(*) from greentycoon.spieler where angelegt > now() - interval '1 hour') >= 60 then
      return jsonb_build_object('ok', false, 'fehler', 'voll'); end if;
    insert into greentycoon.spieler (name, passwort_hash, stadt, email)   -- Passwort, das niemand kennt
    values (v_name, extensions.crypt(encode(extensions.gen_random_bytes(32), 'hex'), extensions.gen_salt('bf', 10)), coalesce(nullif(left(btrim(p_stadt), 30), ''), 'Smogville'), r.email)
    on conflict (lower(name)) do nothing returning id into v;
    if v is null then return jsonb_build_object('ok', false, 'fehler', 'vergeben'); end if;
    insert into greentycoon.anbieter (anbieter, sub, spieler_id, auffrisch) values (r.anbieter, r.sub, v, r.auffrisch);
  elsif r.auffrisch is not null then
    update greentycoon.anbieter set auffrisch = r.auffrisch where anbieter = r.anbieter and sub = r.sub;
  end if;
  delete from greentycoon.anbieter_vorgang where id = r.id;
  return greentycoon._neue_sitzung(v);
end $$;

create function greentycoon.anbieter_von(p_sitzung text) returns jsonb   -- womit ist das Konto verknuepft?
language plpgsql security definer set search_path to '' as $$
declare v uuid := greentycoon._wer(p_sitzung);
begin
  if v is null then return jsonb_build_object('ok', false, 'fehler', 'sitzung'); end if;
  return jsonb_build_object('ok', true, 'liste', coalesce((select jsonb_agg(jsonb_build_object('anbieter', anbieter, 'auffrisch', auffrisch)) from greentycoon.anbieter where spieler_id = v), '[]'::jsonb));
end $$;

do $$
declare f text;
begin
  foreach f in array array['anbieter_start(text,text,text,text,text,text)','anbieter_zurueck(text)','anbieter_fertig(uuid,text,text,text,text)','anbieter_abholen(text,text,text,text)','anbieter_von(text)'] loop
    execute format('revoke all on function greentycoon.%s from public, anon, authenticated', f);
    execute format('grant execute on function greentycoon.%s to service_role', f);
  end loop;
end $$;
