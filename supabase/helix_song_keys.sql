-- Helix Remote: a read-only list of song titles, keys and BPM for the app.
-- Run once in Supabase → SQL Editor. Safe to run again.
-- The view shows only 4 columns (no lyrics, links or notes) and nobody can write through it.

do $$
declare alt text;
begin
  -- find the alternative-key column (the first column whose name starts with "alt")
  select quote_ident(column_name) into alt
  from information_schema.columns
  where table_schema = 'public' and table_name = 'songs' and column_name ilike 'alt%'
  order by ordinal_position
  limit 1;

  execute format(
    'create or replace view public.helix_song_keys as
       select title, subtitle, %s::text as alternative, bpm
       from public.songs
       where is_active is not false',
    coalesce(alt, 'null'));
end $$;

-- Read-only for the app's publishable key.
revoke all on public.helix_song_keys from anon, authenticated;
grant select on public.helix_song_keys to anon;
