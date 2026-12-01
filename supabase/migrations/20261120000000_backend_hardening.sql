alter table public.tasks
  add column if not exists completed_at timestamptz;

alter table public.task_categories
  add column if not exists owner_id uuid references auth.users (id) on delete cascade,
  add column if not exists sort_order smallint not null default 0;

create unique index if not exists task_categories_owner_name_uq
  on public.task_categories (owner_id, lower(name))
  where owner_id is not null;
create index if not exists tasks_owner_done_due_idx
  on public.tasks (owner_id, done, due_at);

drop policy if exists "Authenticated users can read categories" on public.task_categories;
create policy "Users can read global and own categories"
  on public.task_categories for select to authenticated
  using (owner_id is null or (select auth.uid()) = owner_id);
create policy "Users can create their own categories"
  on public.task_categories for insert to authenticated
  with check ((select auth.uid()) = owner_id);
create policy "Users can update their own categories"
  on public.task_categories for update to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);
create policy "Users can delete their own categories"
  on public.task_categories for delete to authenticated
  using ((select auth.uid()) = owner_id);

grant insert, update, delete on public.task_categories to authenticated;

