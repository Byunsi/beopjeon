-- 법전 부수기 순위표
-- Supabase 대시보드 > SQL Editor > New query 에 전부 붙여 넣고 Run 을 누르세요.

create table if not exists public.scores (
  id          bigint generated always as identity primary key,
  created_at  timestamptz not null default now(),
  nickname    text     not null check (char_length(btrim(nickname)) between 1 and 12),
  level       text     not null check (level in ('lecture', 'mid', 'final', 'bar')),
  gpa         numeric(3,2) not null check (gpa between 0 and 4.5),
  grade       text     not null check (grade in ('A+','A0','B+','B0','C+','C0','D+','D0','F')),
  progress    numeric(4,3) not null check (progress between 0 and 1),
  caught      smallint not null check (caught between 0 and 4),
  quiz_ok     smallint not null default 0 check (quiz_ok between 0 and 60),
  quiz_ng     smallint not null default 0 check (quiz_ng between 0 and 60),
  clear_sec   smallint check (clear_sec between 1 and 300)
);

-- 누구나 기록을 보고 추가할 수 있지만, 고치거나 지울 수는 없습니다.
alter table public.scores enable row level security;

drop policy if exists "anyone can read scores" on public.scores;
create policy "anyone can read scores" on public.scores
  for select to anon, authenticated using (true);

drop policy if exists "anyone can add a score" on public.scores;
create policy "anyone can add a score" on public.scores
  for insert to anon, authenticated with check (true);

grant select, insert on public.scores to anon, authenticated;

-- 난이도별로 닉네임마다 가장 좋은 기록 한 줄씩
create or replace view public.leaderboard with (security_invoker = true) as
select distinct on (level, lower(btrim(nickname)))
  btrim(nickname) as nickname, level, gpa, grade, progress, caught, quiz_ok, clear_sec, created_at
from public.scores
order by level, lower(btrim(nickname)), gpa desc, progress desc, clear_sec asc nulls last, created_at asc;

grant select on public.leaderboard to anon, authenticated;
