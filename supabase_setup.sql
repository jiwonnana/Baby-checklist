-- 체크리스트 공유 저장소 준비 (Supabase SQL Editor에서 한 번만 실행)
-- 프로젝트: https://vmrcstnytblkogsvepkz.supabase.co

create table if not exists public.checklists (
  room_id text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

-- 페이지가 쓰는 publishable key는 anon 역할로 동작합니다.
grant select, insert, update on public.checklists to anon;

alter table public.checklists enable row level security;

drop policy if exists "checklists read" on public.checklists;
drop policy if exists "checklists insert" on public.checklists;
drop policy if exists "checklists update" on public.checklists;

create policy "checklists read"   on public.checklists for select to anon using (true);
create policy "checklists insert" on public.checklists for insert to anon with check (true);
create policy "checklists update" on public.checklists for update to anon using (true) with check (true);

-- Realtime(postgres_changes)로 다른 기기의 변경을 즉시 받기 위해 publication에 넣습니다.
do $$
begin
  alter publication supabase_realtime add table public.checklists;
exception when duplicate_object then null;
end $$;
