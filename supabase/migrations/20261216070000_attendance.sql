create table public.app_settings (
  id boolean primary key default true,
  arrival_enabled boolean not null default true,
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id) on delete set null,
  constraint app_settings_singleton check (id)
);

insert into public.app_settings (id) values (true)
on conflict (id) do nothing;

create table public.attendance (
  id uuid primary key,
  driver_id uuid not null references public.profiles (id),
  work_date date not null,
  clock_in_at timestamptz not null,
  clock_in_device_at timestamptz not null,
  clock_in_is_offline boolean not null,
  clock_in_received_at timestamptz not null default now(),
  clock_out_at timestamptz,
  clock_out_device_at timestamptz,
  clock_out_is_offline boolean,
  clock_out_received_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint attendance_one_per_day unique (driver_id, work_date),
  constraint attendance_out_after_in check (clock_out_at is null or clock_out_at > clock_in_at),
  constraint attendance_out_fields_check check (
    (clock_out_at is null and clock_out_device_at is null and clock_out_is_offline is null and clock_out_received_at is null)
    or (clock_out_at is not null and clock_out_device_at is not null and clock_out_is_offline is not null and clock_out_received_at is not null)
  )
);

create index attendance_work_date_idx on public.attendance (work_date);

alter table public.app_settings enable row level security;
alter table public.attendance enable row level security;

create policy app_settings_select on public.app_settings
  for select to authenticated
  using ((select private.current_app_role()) is not null);

create policy attendance_select on public.attendance
  for select to authenticated
  using (
    (select private.current_app_role()) in ('director', 'admin')
    or (driver_id = (select auth.uid()) and (select private.current_app_role()) = 'driver')
  );

create or replace view public.attendance_log
with (security_invoker = true)
as
select
  a.id,
  a.driver_id,
  p.full_name as driver_name,
  a.work_date,
  a.clock_in_at,
  a.clock_in_is_offline,
  a.clock_out_at,
  a.clock_out_is_offline,
  case
    when a.clock_out_at is not null then 'closed'
    when a.work_date < (now() at time zone 'Asia/Jakarta')::date then 'incomplete'
    else 'open'
  end as state,
  case
    when a.clock_out_at is not null then extract(epoch from a.clock_out_at - a.clock_in_at)::bigint
  end as duration_seconds,
  a.work_date = (now() at time zone 'Asia/Jakarta')::date as is_today
from public.attendance a
join public.profiles p on p.id = a.driver_id;

revoke all on table public.app_settings, public.attendance, public.attendance_log from public, anon, authenticated;
grant select on table public.app_settings, public.attendance, public.attendance_log to authenticated;

create or replace function private.clock_in(
  p_attendance_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean
)
returns public.attendance
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.attendance;
  v_at timestamptz;
  v_date date;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_attendance_id is null or p_device_at is null or p_is_offline is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_row from public.attendance where id = p_attendance_id;
  if found then
    if v_row.driver_id <> v_uid then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    return v_row;
  end if;

  v_at := private.resolve_event_time(p_device_at, p_is_offline);
  v_date := (v_at at time zone private.app_timezone())::date;

  insert into public.attendance (
    id, driver_id, work_date, clock_in_at, clock_in_device_at, clock_in_is_offline
  )
  values (
    p_attendance_id, v_uid, v_date, v_at, p_device_at, p_is_offline
  )
  on conflict (driver_id, work_date) do nothing
  returning * into v_row;

  if not found then
    select a.id into p_attendance_id
    from public.attendance a
    where a.driver_id = v_uid and a.work_date = v_date;
    raise exception 'already_clocked_in' using errcode = 'P0001', detail = p_attendance_id::text;
  end if;

  return v_row;
end;
$$;

create or replace function private.clock_out(
  p_attendance_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean
)
returns public.attendance
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.attendance;
  v_at timestamptz;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_attendance_id is null or p_device_at is null or p_is_offline is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_row from public.attendance where id = p_attendance_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_row.driver_id <> v_uid then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_row.clock_out_at is not null then
    return v_row;
  end if;

  v_at := private.resolve_event_time(p_device_at, p_is_offline);

  if (v_at at time zone private.app_timezone())::date <> v_row.work_date then
    raise exception 'attendance_day_ended' using errcode = 'P0001';
  end if;
  if v_at <= v_row.clock_in_at then
    raise exception 'clock_out_before_clock_in' using errcode = '22008';
  end if;

  update public.attendance
  set clock_out_at = v_at,
      clock_out_device_at = p_device_at,
      clock_out_is_offline = p_is_offline,
      clock_out_received_at = now(),
      updated_at = now()
  where id = p_attendance_id
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function private.set_arrival_enabled(p_enabled boolean)
returns public.app_settings
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.app_settings;
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_enabled is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  update public.app_settings
  set arrival_enabled = p_enabled,
      updated_at = now(),
      updated_by = auth.uid()
  where id
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function private.guard_arrival_enabled()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not coalesce((select s.arrival_enabled from public.app_settings s where s.id), true) then
    raise exception 'arrival_disabled' using errcode = 'P0001';
  end if;
  return new;
end;
$$;

create trigger pickup_arrivals_guard_enabled
  before insert on public.pickup_arrivals
  for each row execute function private.guard_arrival_enabled();

create or replace function public.clock_in(
  p_attendance_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean
)
returns public.attendance
language sql
security invoker
set search_path = ''
as $$
  select * from private.clock_in(p_attendance_id, p_device_at, p_is_offline)
$$;

create or replace function public.clock_out(
  p_attendance_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean
)
returns public.attendance
language sql
security invoker
set search_path = ''
as $$
  select * from private.clock_out(p_attendance_id, p_device_at, p_is_offline)
$$;

create or replace function public.set_arrival_enabled(p_enabled boolean)
returns public.app_settings
language sql
security invoker
set search_path = ''
as $$
  select * from private.set_arrival_enabled(p_enabled)
$$;

revoke all on function private.clock_in(uuid, timestamptz, boolean) from public, anon, authenticated;
revoke all on function private.clock_out(uuid, timestamptz, boolean) from public, anon, authenticated;
revoke all on function private.set_arrival_enabled(boolean) from public, anon, authenticated;
revoke all on function private.guard_arrival_enabled() from public, anon, authenticated;

grant execute on function private.clock_in(uuid, timestamptz, boolean) to authenticated;
grant execute on function private.clock_out(uuid, timestamptz, boolean) to authenticated;
grant execute on function private.set_arrival_enabled(boolean) to authenticated;

revoke all on function public.clock_in(uuid, timestamptz, boolean) from public, anon;
revoke all on function public.clock_out(uuid, timestamptz, boolean) from public, anon;
revoke all on function public.set_arrival_enabled(boolean) from public, anon;

grant execute on function public.clock_in(uuid, timestamptz, boolean) to authenticated;
grant execute on function public.clock_out(uuid, timestamptz, boolean) to authenticated;
grant execute on function public.set_arrival_enabled(boolean) to authenticated;

alter table public.menu_settings drop constraint menu_settings_key_check;
alter table public.menu_settings
  add constraint menu_settings_key_check check (menu_key in ('dashboard', 'shifts', 'rekap', 'attendance'));

insert into public.menu_settings (menu_key)
values ('attendance')
on conflict (menu_key) do nothing;
