-- ============================================================
-- マスタ（食べ物・予定候補）に「優先度」と「場所」を追加
--   priority : 星の数 0〜3（デフォルト 0）＝優先度
--   location : 場所名（任意）。同じ場所名には UI 上で自動的に同じ色がつく
-- Supabase ダッシュボード → SQL Editor に貼り付けて Run。
-- ============================================================

alter table public.food_items add column if not exists priority smallint not null default 0;
alter table public.food_items add column if not exists location text;
alter table public.plan_items add column if not exists priority smallint not null default 0;
alter table public.plan_items add column if not exists location text;

-- 優先度は 0〜3 に制限
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'food_items_priority_chk') then
    alter table public.food_items add constraint food_items_priority_chk check (priority between 0 and 3);
  end if;
  if not exists (select 1 from pg_constraint where conname = 'plan_items_priority_chk') then
    alter table public.plan_items add constraint plan_items_priority_chk check (priority between 0 and 3);
  end if;
end $$;
