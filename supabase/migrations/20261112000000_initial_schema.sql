create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username text not null
    check (username = btrim(username) and username ~ '^[A-Za-z0-9_]{3,30}$'),
  full_name text not null check (length(btrim(full_name)) between 1 and 120),
  gender text not null check (length(btrim(gender)) between 1 and 40),
  civil_status text not null check (length(btrim(civil_status)) between 1 and 40),
  birthdate date not null,
  avatar_key text not null default 'avatar1'
    check (length(btrim(avatar_key)) between 1 and 80),
  created_at timestamptz not null default now()
);

create unique index profiles_username_lower_uq
  on public.profiles (lower(username));

create table public.task_categories (
  id text primary key,
  name text not null unique check (length(btrim(name)) between 1 and 60)
);

insert into public.task_categories (id, name) values
  ('personal', 'Personal'),
  ('work', 'Work'),
  ('home', 'Home'),
  ('wishlist', 'Wishlist'),
  ('birthday-plan', 'Birthday plan');

create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  category_id text not null references public.task_categories (id),
  title text not null check (length(btrim(title)) between 1 and 500),
  priority smallint not null default 0 check (priority between 0 and 2),
  due_at timestamptz,
  has_time boolean not null default false,
  notify boolean not null default false,
  done boolean not null default false,
  created_at timestamptz not null default now(),
  constraint tasks_time_requires_due_date check (not has_time or due_at is not null)
);

create index tasks_owner_due_at_idx
  on public.tasks (owner_id, due_at);
create index tasks_owner_category_idx
  on public.tasks (owner_id, category_id);

alter table public.profiles enable row level security;
alter table public.task_categories enable row level security;
alter table public.tasks enable row level security;

create policy "Users can read their own profile"
  on public.profiles for select to authenticated
  using ((select auth.uid()) = id);
create policy "Users can update their own profile"
  on public.profiles for update to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

create policy "Authenticated users can read categories"
  on public.task_categories for select to authenticated
  using (true);

create policy "Users can read their own tasks"
  on public.tasks for select to authenticated
  using ((select auth.uid()) = owner_id);
create policy "Users can create their own tasks"
  on public.tasks for insert to authenticated
  with check ((select auth.uid()) = owner_id);
create policy "Users can update their own tasks"
  on public.tasks for update to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);
create policy "Users can delete their own tasks"
  on public.tasks for delete to authenticated
  using ((select auth.uid()) = owner_id);

revoke all on public.profiles, public.task_categories, public.tasks
  from PUBLIC, anon, authenticated;
grant select on public.profiles to authenticated;
grant update (username, full_name, gender, civil_status, birthdate, avatar_key)
  on public.profiles to authenticated;
grant select on public.task_categories to authenticated;
grant select, insert, update, delete on public.tasks to authenticated;

create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (
    id, username, full_name, gender, civil_status, birthdate
  ) values (
    new.id,
    btrim(new.raw_user_meta_data ->> 'username'),
    btrim(new.raw_user_meta_data ->> 'full_name'),
    btrim(new.raw_user_meta_data ->> 'gender'),
    btrim(new.raw_user_meta_data ->> 'civil_status'),
    (new.raw_user_meta_data ->> 'birthdate')::date
  );
  return new;
end;
$$;

revoke all on function public.handle_new_user() from PUBLIC, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
