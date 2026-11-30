-- Mozaic database setup. Paste this whole file in Supabase > SQL Editor and click Run.

-- 1) Profiles: one per user. Demo profiles have no user_id.
create table if not exists public.profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique references auth.users (id) on delete cascade,
  username text not null,
  display_name text,
  birth_year int,
  city text,
  bio text,
  interests text[] not null default '{}',
  scores jsonb not null default '{}'::jsonb,
  personality_type text not null default '',
  created_at timestamptz not null default now()
);
create unique index if not exists profiles_username_lower_idx on public.profiles (lower(username));

-- 2) Posts for the Discover feed
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles (id) on delete cascade,
  body text not null check (char_length(body) between 1 and 280),
  created_at timestamptz not null default now()
);
create index if not exists posts_created_idx on public.posts (created_at desc);

-- 3) Row Level Security: logged-in users can read everything,
--    but only create and change their own data.
alter table public.profiles enable row level security;
alter table public.posts enable row level security;

drop policy if exists "profiles_read" on public.profiles;
create policy "profiles_read" on public.profiles
  for select to authenticated using (true);

drop policy if exists "profiles_insert_own" on public.profiles;
create policy "profiles_insert_own" on public.profiles
  for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "profiles_update_own" on public.profiles;
create policy "profiles_update_own" on public.profiles
  for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

drop policy if exists "posts_read" on public.posts;
create policy "posts_read" on public.posts
  for select to authenticated using (true);

drop policy if exists "posts_insert_own" on public.posts;
create policy "posts_insert_own" on public.posts
  for insert to authenticated
  with check (exists (
    select 1 from public.profiles p where p.id = author_id and p.user_id = auth.uid()
  ));

drop policy if exists "posts_delete_own" on public.posts;
create policy "posts_delete_own" on public.posts
  for delete to authenticated
  using (exists (
    select 1 from public.profiles p where p.id = author_id and p.user_id = auth.uid()
  ));

-- 4) Lets the sign-up screen check a username before the account exists
create or replace function public.username_available(name text)
returns boolean
language sql
security definer
set search_path = public
as $$
  select not exists (select 1 from public.profiles where lower(username) = lower(name));
$$;
grant execute on function public.username_available(text) to anon, authenticated;

-- 5) Demo profiles (fictional people, so Discover and Vibe Match look alive)
insert into public.profiles (username, display_name, city, bio, interests, scores, personality_type) values
('aria_lune', 'Aria', 'Cluj-Napoca', 'Chasing new sounds and good company.', array['Music','Travel','Art'],
  '{"openness":6,"conscientiousness":1,"extraversion":5,"agreeableness":2,"stability":1}', 'The Spark'),
('mira_dreams', 'Mira', 'Iași', 'Building little worlds out of words and colors.', array['Art','Books','Journaling'],
  '{"openness":6,"conscientiousness":1,"extraversion":2,"agreeableness":5,"stability":1}', 'The Dreamweaver'),
('leo_wander', 'Leo', 'Brașov', 'Slow trips, strong coffee, long walks.', array['Travel','Nature','Photography'],
  '{"openness":6,"conscientiousness":2,"extraversion":1,"agreeableness":2,"stability":4}', 'The Wanderer'),
('nico_makes', 'Nico', 'Timișoara', 'If it is half-finished, I am on it.', array['Design','Art','Gaming'],
  '{"openness":5,"conscientiousness":5,"extraversion":2,"agreeableness":1,"stability":2}', 'The Maker'),
('dara_curates', 'Dara', 'Bucharest', 'Moodboards, playlists and one very good shelf.', array['Fashion','Design','Music'],
  '{"openness":2,"conscientiousness":5,"extraversion":5,"agreeableness":1,"stability":2}', 'The Curator'),
('teo_keeps', 'Teo', 'Bucharest', 'The friend who remembers your birthday.', array['Cooking','Books','Film'],
  '{"openness":1,"conscientiousness":5,"extraversion":2,"agreeableness":5,"stability":2}', 'The Keeper'),
('ioana_calm', 'Ioana', 'Iași', 'Calm planner, cozy corners.', array['Journaling','Nature','Books'],
  '{"openness":2,"conscientiousness":5,"extraversion":1,"agreeableness":2,"stability":5}', 'The Anchor'),
('vlad_connects', 'Vlad', 'Cluj-Napoca', 'Always organizing the next meetup.', array['Music','Dance','Travel'],
  '{"openness":2,"conscientiousness":1,"extraversion":5,"agreeableness":5,"stability":2}', 'The Connector'),
('cami_spot', 'Cami', 'Bucharest', 'Stage lights are my natural habitat.', array['Dance','Fashion','Music'],
  '{"openness":2,"conscientiousness":2,"extraversion":6,"agreeableness":1,"stability":4}', 'The Headliner'),
('sofi_haven', 'Sofi', 'Timișoara', 'Tea, plants and quiet kindness.', array['Nature','Cooking','Journaling'],
  '{"openness":1,"conscientiousness":2,"extraversion":1,"agreeableness":6,"stability":5}', 'The Haven'),
('radu_beats', 'Radu', 'Bucharest', 'Live music over everything.', array['Music','Gaming','Film'],
  '{"openness":5,"conscientiousness":2,"extraversion":5,"agreeableness":1,"stability":2}', 'The Spark'),
('elena_frames', 'Elena', 'Iași', 'Photographing small moments for people I love.', array['Photography','Art','Thrifting'],
  '{"openness":5,"conscientiousness":1,"extraversion":2,"agreeableness":5,"stability":2}', 'The Dreamweaver')
on conflict do nothing;

insert into public.posts (author_id, body, created_at)
select p.id, v.body, now() - make_interval(hours => v.hours_ago)
from (values
  ('aria_lune', 'Found a tiny record shop today. Walked in for five minutes, left after an hour.', 2),
  ('mira_dreams', 'New moodboard: lavender skies, old film grain and handwritten notes.', 5),
  ('leo_wander', 'The best part of any trip is the train ride before you arrive.', 9),
  ('nico_makes', 'Finished the poster series! Three weeks, two redesigns, zero regrets.', 14),
  ('dara_curates', 'Rebuilt my playlist for rainy days. Send me your favorite song for it.', 20),
  ('teo_keeps', 'Cooked for six friends tonight. Nobody left hungry, that is the whole goal.', 26),
  ('ioana_calm', 'Sunday reset: planner open, tea ready, phone on silent.', 30),
  ('vlad_connects', 'Who is up for a small open-mic meetup in Cluj next month?', 36),
  ('cami_spot', 'Dance class tonight was a mood. New choreo is coming!', 41),
  ('sofi_haven', 'My balcony plants are finally blooming. Little wins matter.', 48),
  ('radu_beats', 'Anyone else counting the days until the next festival season?', 55),
  ('elena_frames', 'Golden hour in the old town. Some days the light does all the work.', 60)
) as v(username, body, hours_ago)
join public.profiles p on p.username = v.username;

-- 6) AFTER you create the demo user (Authentication > Users > Add user,
--    email demo@mozaic.app, password MozaicDemo2026!, auto-confirm ON), run this too:
-- insert into public.profiles (user_id, username, display_name, city, bio, interests, scores, personality_type)
-- select id, 'demo', 'Demo Visitor', 'Bucharest', 'Exploring Mozaic.', array['Music','Travel','Art'],
--   '{"openness":6,"conscientiousness":2,"extraversion":4,"agreeableness":2,"stability":1}', 'The Spark'
-- from auth.users where email = 'demo@mozaic.app';
