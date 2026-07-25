-- ============================================================
-- マスタ（食べ物・予定候補）を旅程ごとに分ける
-- これまで user_id 単位（全旅程共通）だったマスタに trip_id を追加し、
-- 旅程オーナー基準の RLS に変更する。
-- 既存データは trip_id が null のため各旅程には表示されない（空から開始）。
-- Supabase ダッシュボード → SQL Editor に貼り付けて Run。
-- ============================================================

-- ── trip_id 列を追加 ──
alter table public.food_items
  add column if not exists trip_id uuid references public.trips on delete cascade;
alter table public.plan_items
  add column if not exists trip_id uuid references public.trips on delete cascade;

-- ── RLS を旅程オーナー基準に変更 ──
drop policy if exists "food_items_owner_all" on public.food_items;
create policy "food_items_owner_all"
  on public.food_items for all
  using (public.is_trip_owner(trip_id))
  with check (public.is_trip_owner(trip_id));

drop policy if exists "plan_items_owner_all" on public.plan_items;
create policy "plan_items_owner_all"
  on public.plan_items for all
  using (public.is_trip_owner(trip_id))
  with check (public.is_trip_owner(trip_id));

-- ── user_id を任意に（trip_id 基準で判定するため）──
alter table public.food_items alter column user_id drop not null;
alter table public.plan_items alter column user_id drop not null;

-- 旧データ（trip_id が null の user 単位マスタ）を掃除したい場合は下記を実行:
-- delete from public.food_items where trip_id is null;
-- delete from public.plan_items where trip_id is null;
