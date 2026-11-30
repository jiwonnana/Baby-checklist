# baby-checklist

출산·아기 생활용품·제왕·조리원 준비물 체크리스트 (모바일 Safari용 단일 HTML 페이지)

- 탭: 🍼 출산 / 👶 아기 생활용품(의류·침구·목욕·수유/돌봄·거실) / 🏥 제왕 입원 / 🌷 조리원
- 체크 상태는 브라우저 `localStorage`(`jwon-baby-checklist-v1`)에 자동 저장되고, Supabase `public.checklists` 테이블의 방(room)에 실시간으로 공유됩니다.
- 예전 버전 저장본은 처음 열 때 새 탭 구조로 자동 병합되고, 원본은 `jwon-baby-checklist-backup-v1` 키에 한 번 백업됩니다.
- GitHub Pages: Settings → Pages → Source "Deploy from a branch" → Branch `main` / `(root)`

## 공유(방) 구조

- 주소에 `?room=(방코드)`가 있으면 그 방을 쓰고, 없으면 저장된 방 → 기본 방 순서로 고릅니다.
- 기본 방 코드는 **공개 저장소에 적지 않고 따로 관리하는 임의 코드**입니다(가족끼리 공유 링크로만 주고받아요). 예전에 쓰던 코드는 코드 안에서 새 방으로 자동 안내됩니다(`LEGACY_ROOMS`).
- 헤더의 **🔗 공유** 버튼을 누르면 `?room=`이 붙은 링크가 클립보드에 복사됩니다. 남편 폰에서 그 링크를 열면 같은 목록을 함께 봅니다.
- 한쪽에서 칩·메모·품목을 바꾸면 `localStorage`에 저장되고 곧바로 서버에 upsert됩니다.
- 다른 기기의 변경은 Realtime(`postgres_changes`)으로 받고, 사파리가 백그라운드에서 돌아올 때(`visibilitychange`/`focus`)와 20초 주기로도 서버 상태를 다시 확인합니다.

## Supabase 준비 (SQL Editor에서 한 번)

```sql
create table if not exists public.checklists (
  room_id text primary key,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.checklists enable row level security;

drop policy if exists "checklists read" on public.checklists;
drop policy if exists "checklists insert" on public.checklists;
drop policy if exists "checklists update" on public.checklists;
create policy "checklists read"   on public.checklists for select to anon using (true);
create policy "checklists insert" on public.checklists for insert to anon with check (true);
create policy "checklists update" on public.checklists for update to anon using (true) with check (true);

-- Realtime(postgres_changes) 이벤트를 받으려면 테이블을 publication에 넣습니다.
do $$
begin
  alter publication supabase_realtime add table public.checklists;
exception when duplicate_object then null;
end $$;
```

테이블이 없거나(404 / `PGRST205` / `42P01`) 권한이 없으면 페이지는 죽지 않고 **이 기기에만 저장되는 로컬 모드**로 동작하며, 상단에 안내 문구만 표시합니다. 테이블이 만들어지면 새로고침 없이 자동으로 공유가 켜집니다(20초 주기 재확인).

## 보안 참고

- Publishable key는 페이지 소스에 공개되는 키입니다. 위 정책은 방 코드를 아는 사람이 읽고 쓸 수 있게 하는 설정이라, 방 코드는 공유 링크를 받은 사람만 알도록 관리하세요.
