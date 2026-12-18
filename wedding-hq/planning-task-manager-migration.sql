-- Wedding HQ Planning Task Manager fields
-- Run once in Supabase SQL Editor. Existing tasks are preserved and receive sensible defaults.
alter table public.wedding_items
  add column if not exists task_priority text not null default 'medium',
  add column if not exists task_assignee text not null default 'both',
  add column if not exists task_category text not null default 'general';

alter table public.wedding_items
  drop constraint if exists wedding_items_task_priority_check,
  add constraint wedding_items_task_priority_check
    check (task_priority in ('high','medium','low'));

alter table public.wedding_items
  drop constraint if exists wedding_items_task_assignee_check,
  add constraint wedding_items_task_assignee_check
    check (task_assignee in ('ruby','omar','both'));

alter table public.wedding_items
  drop constraint if exists wedding_items_task_category_check,
  add constraint wedding_items_task_category_check
    check (task_category in ('general','church','vendors','decor','guests','reception','budget','wedding_party','tornaboda','bach'));
