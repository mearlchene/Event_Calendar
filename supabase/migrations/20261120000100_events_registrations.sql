create table public.events (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  name text not null check (length(btrim(name)) between 1 and 200),
  starts_at timestamptz not null,
  venue text not null default '' check (length(venue) <= 300),
  description text not null default '' check (length(description) <= 5000),
  registration_fee numeric(12,2) not null default 0
    check (registration_fee between 0 and 9999999999.99),
  created_at timestamptz not null default now()
);

create index events_starts_at_idx on public.events (starts_at);
create index events_owner_starts_at_idx on public.events (owner_id, starts_at);

create table public.event_registrations (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events (id) on delete cascade,
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  name text not null check (length(btrim(name)) between 1 and 200),
  paid boolean not null default false,
  registered_at timestamptz not null default now(),
  unique (event_id, user_id)
);

create index event_registrations_event_registered_idx
  on public.event_registrations (event_id, registered_at);
create index event_registrations_user_idx
  on public.event_registrations (user_id);

create table public.event_attendance (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events (id) on delete cascade,
  recorded_by uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  registration_id uuid references public.event_registrations (id) on delete set null,
  name text not null check (length(btrim(name)) between 1 and 200),
  checked_in_at timestamptz not null default now(),
  unique (event_id, registration_id)
);

create function public.set_registration_payment()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  fee numeric(12,2);
begin
  select e.registration_fee into fee
  from public.events e
  where e.id = new.event_id;

  if fee is null then
    raise exception 'Event not found';
  end if;

  new.paid := fee <= 0;
  return new;
end;
$$;

revoke all on function public.set_registration_payment()
  from PUBLIC, anon, authenticated;

create trigger set_registration_payment
  before insert on public.event_registrations
  for each row execute function public.set_registration_payment();

create index event_attendance_event_checked_idx
  on public.event_attendance (event_id, checked_in_at);

alter table public.events enable row level security;
alter table public.event_registrations enable row level security;
alter table public.event_attendance enable row level security;

create policy "Authenticated users can read events"
  on public.events for select to authenticated using (true);
create policy "Users can create events"
  on public.events for insert to authenticated
  with check ((select auth.uid()) = owner_id);
create policy "Organizers can update events"
  on public.events for update to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);
create policy "Organizers can delete events"
  on public.events for delete to authenticated
  using ((select auth.uid()) = owner_id);

create policy "Users can read own registrations"
  on public.event_registrations for select to authenticated
  using (
    (select auth.uid()) = user_id
    or exists (
      select 1 from public.events e
      where e.id = event_id and e.owner_id = (select auth.uid())
    )
  );
create policy "Users can register themselves"
  on public.event_registrations for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1 from public.events e
      where e.id = event_id
    )
  );
create policy "Users can cancel own registrations"
  on public.event_registrations for delete to authenticated
  using ((select auth.uid()) = user_id);
create policy "Organizers can update registration payment"
  on public.event_registrations for update to authenticated
  using (
    exists (
      select 1 from public.events e
      where e.id = event_id and e.owner_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1 from public.events e
      where e.id = event_id and e.owner_id = (select auth.uid())
    )
  );

create policy "Organizers can read attendance"
  on public.event_attendance for select to authenticated
  using (
    exists (
      select 1 from public.events e
      where e.id = event_id and e.owner_id = (select auth.uid())
    )
  );
create policy "Organizers can record attendance"
  on public.event_attendance for insert to authenticated
  with check (
    (select auth.uid()) = recorded_by
    and exists (
      select 1 from public.events e
      where e.id = event_id and e.owner_id = (select auth.uid())
    )
  );
create policy "Organizers can delete attendance"
  on public.event_attendance for delete to authenticated
  using (
    exists (
      select 1 from public.events e
      where e.id = event_id and e.owner_id = (select auth.uid())
    )
  );

revoke all on public.events, public.event_registrations, public.event_attendance
  from PUBLIC, anon, authenticated;
grant select, insert, update, delete on public.events to authenticated;
grant select, insert, delete on public.event_registrations to authenticated;
grant update (paid) on public.event_registrations to authenticated;
grant select, insert, delete on public.event_attendance to authenticated;
