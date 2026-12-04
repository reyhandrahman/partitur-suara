-- Partitur Suara: short share links.
-- Run once in Supabase: Dashboard → SQL Editor → New query → paste → Run.
--
-- The site only ever calls the two functions below (with the publishable key).
-- The table itself has row level security on and no policies, so nobody can
-- list, change or delete songs directly. Each share gets a random 10-character id.

create table if not exists public.songs (
  id         text primary key,
  data       text not null check (length(data) <= 200000), -- packed song, same format as the long links
  created_at timestamptz not null default now()
);

alter table public.songs enable row level security;
revoke all on table public.songs from anon, authenticated;

-- Save a song and return its short id.
create or replace function public.share_song(p_data text)
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_id text;
begin
  if p_data is null or length(p_data) = 0 or length(p_data) > 200000 then
    raise exception 'song data missing or too large';
  end if;
  loop
    v_id := substr(replace(gen_random_uuid()::text, '-', ''), 1, 10);
    begin
      insert into public.songs (id, data) values (v_id, p_data);
      return v_id;
    exception when unique_violation then
      -- extremely rare id clash: try another
    end;
  end loop;
end;
$$;

-- Read one song by its id (returns null if it does not exist).
create or replace function public.get_song(p_id text)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select data from public.songs where id = p_id;
$$;

revoke all on function public.share_song(text) from public;
revoke all on function public.get_song(text) from public;
grant execute on function public.share_song(text) to anon, authenticated;
grant execute on function public.get_song(text) to anon, authenticated;

-- ============================================================
-- Library sync with a library code (added later).
-- Safe to re-run this whole file: everything above uses
-- "if not exists" / "create or replace".
--
-- The code itself is never stored: rows are keyed by its sha256 hash.
-- Whoever has the code can read and replace that library.

create table if not exists public.libraries (
  id         text primary key,                                  -- sha256(code), hex
  data       text not null check (length(data) <= 5000000),     -- packed library
  updated_at timestamptz not null default now()
);

alter table public.libraries enable row level security;
revoke all on table public.libraries from anon, authenticated;

create or replace function public.lib_get(p_code text)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select data from public.libraries
  where id = encode(sha256(convert_to(p_code, 'UTF8')), 'hex');
$$;

create or replace function public.lib_put(p_code text, p_data text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_code is null or length(p_code) < 16 then
    raise exception 'library code too short';
  end if;
  if p_data is null or length(p_data) = 0 or length(p_data) > 5000000 then
    raise exception 'library data missing or too large';
  end if;
  insert into public.libraries (id, data, updated_at)
  values (encode(sha256(convert_to(p_code, 'UTF8')), 'hex'), p_data, now())
  on conflict (id) do update set data = excluded.data, updated_at = now();
end;
$$;

revoke all on function public.lib_get(text) from public;
revoke all on function public.lib_put(text, text) from public;
grant execute on function public.lib_get(text) to anon, authenticated;
grant execute on function public.lib_put(text, text) to anon, authenticated;
