create or replace function public.validate_task_category()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1
    from public.task_categories c
    where c.id = new.category_id
      and (c.owner_id is null or c.owner_id = (select auth.uid()))
  ) then
    raise exception 'Invalid task category';
  end
  return new;
end;
$$;

revoke all on function public.validate_task_category()
  from public, anon, authenticated;

drop trigger if exists validate_task_category on public.tasks;
create trigger validate_task_category
  before insert or update of category_id on public.tasks
  for each row execute function public.validate_task_category();

create or replace function public.validate_attendance()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  event_owner uuid;
begin
  select e.owner_id into event_owner
  from public.events e
  where e.id = new.event_id;

  if event_owner is null or event_owner <> (select auth.uid()) then
    raise exception 'Only the event organizer can record attendance';
  end if;

  if new.recorded_by <> (select auth.uid()) then
    raise exception 'Attendance recorder must match the authenticated user';
  end if;

  if new.registration_id is not null then
    if not exists (
      select 1
      from public.event_registrations r
      where r.id = new.registration_id
        and r.event_id = new.event_id
        and r.paid = true
    ) then
      raise exception 'Registration is missing or unpaid';
    end if;
  end if;

  return new;
end;
$$;

revoke all on function public.validate_attendance()
  from public, anon, authenticated;

drop trigger if exists validate_attendance on public.event_attendance;
create trigger validate_attendance
  before insert or update on public.event_attendance
  for each row execute function public.validate_attendance();

create or replace function public.validate_registration()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  event_fee numeric(12,2);
  event_starts_at timestamptz;
begin
  if new.user_id <> (select auth.uid()) then
    raise exception 'Users can only register themselves';
  end if;

  select e.registration_fee, e.starts_at
  into event_fee, event_starts_at
  from public.events e
  where e.id = new.event_id;

  if event_fee is null then
    raise exception 'Event not found';
  end if;

  if event_starts_at <= now() then
    raise exception 'Registration is closed';
  end if;

  new.paid := event_fee <= 0;
  return new;
end;
$$;

revoke all on function public.validate_registration()
  from public, anon, authenticated;

drop trigger if exists set_registration_payment on public.event_registrations;
drop trigger if exists validate_registration on public.event_registrations;
create trigger validate_registration
  before insert on public.event_registrations
  for each row execute function public.validate_registration();

create or replace function public.normalize_registration_payment()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  event_fee numeric(12,2);
begin
  select e.registration_fee into event_fee
  from public.events e
  where e.id = new.event_id;

  if event_fee <= 0 then
    new.paid := true;
  end if;
  return new;
end;
$$;

revoke all on function public.normalize_registration_payment()
  from public, anon, authenticated;

drop trigger if exists normalize_registration_payment on public.event_registrations;
create trigger normalize_registration_payment
  before update of paid on public.event_registrations
  for each row execute function public.normalize_registration_payment();

