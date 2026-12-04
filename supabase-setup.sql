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
