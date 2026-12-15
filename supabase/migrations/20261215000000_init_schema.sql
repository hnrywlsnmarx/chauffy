create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null default '',
  role text not null default 'driver',
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_role_check check (role in ('driver', 'director', 'admin'))
);

create table public.work_policies (
  id uuid primary key default gen_random_uuid(),
  effective_from date not null unique,
  normal_daily_minutes integer,
  weekend_days smallint[] not null default '{6,7}',
  weekend_is_overtime boolean not null default false,
  max_open_hours integer not null default 24,
  note text,
  created_by uuid references public.profiles (id) default auth.uid(),
  created_at timestamptz not null default now(),
  constraint work_policies_normal_check check (normal_daily_minutes is null or normal_daily_minutes between 0 and 1440),
  constraint work_policies_weekend_check check (weekend_days <@ '{1,2,3,4,5,6,7}'::smallint[]),
  constraint work_policies_max_open_check check (max_open_hours between 1 and 72)
);

create table public.shifts (
  id uuid primary key,
  driver_id uuid not null references public.profiles (id),
  shift_date date not null,
  start_at timestamptz not null,
  start_device_at timestamptz not null,
  start_is_offline boolean not null,
  start_received_at timestamptz not null default now(),
  start_location_status text not null,
  start_lat double precision,
  start_lng double precision,
  start_accuracy_m real,
  end_at timestamptz,
  end_device_at timestamptz,
  end_is_offline boolean,
  end_received_at timestamptz,
  end_location_status text,
  end_lat double precision,
  end_lng double precision,
  end_accuracy_m real,
  flagged_incomplete_at timestamptz,
  corrected_at timestamptz,
  corrected_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint shifts_end_after_start check (end_at is null or end_at > start_at),
  constraint shifts_end_fields_check check (
    end_at is not null
    or (end_device_at is null and end_is_offline is null and end_received_at is null
        and end_location_status is null and end_lat is null and end_lng is null and end_accuracy_m is null)
  ),
  constraint shifts_start_status_check check (start_location_status in ('ok', 'denied', 'unavailable')),
  constraint shifts_end_status_check check (end_location_status is null or end_location_status in ('ok', 'denied', 'unavailable')),
  constraint shifts_start_coords_check check (
    (start_location_status = 'ok') = (start_lat is not null and start_lng is not null)
  ),
  constraint shifts_end_coords_check check (
    (end_lat is null) = (end_lng is null)
    and (end_lat is null or end_location_status = 'ok')
    and (end_location_status is distinct from 'ok' or end_lat is not null)
  ),
  constraint shifts_lat_check check (start_lat between -90 and 90 and end_lat between -90 and 90),
  constraint shifts_lng_check check (start_lng between -180 and 180 and end_lng between -180 and 180),
  constraint shifts_accuracy_check check (start_accuracy_m >= 0 and end_accuracy_m >= 0)
);

create unique index shifts_one_open_per_driver
  on public.shifts (driver_id)
  where end_at is null and flagged_incomplete_at is null;
create index shifts_driver_date_idx on public.shifts (driver_id, shift_date);
create index shifts_date_idx on public.shifts (shift_date);

create table public.location_points (
  id uuid primary key,
  shift_id uuid not null references public.shifts (id) on delete cascade,
  driver_id uuid not null references public.profiles (id),
  recorded_at timestamptz not null,
  received_at timestamptz not null default now(),
  lat double precision not null,
  lng double precision not null,
  accuracy_m real,
  speed_mps real,
  heading_deg real,
  constraint location_points_lat_check check (lat between -90 and 90),
  constraint location_points_lng_check check (lng between -180 and 180),
  constraint location_points_accuracy_check check (accuracy_m >= 0),
  constraint location_points_speed_check check (speed_mps >= 0),
  constraint location_points_heading_check check (heading_deg >= 0 and heading_deg < 360)
);

create index location_points_shift_recorded_idx on public.location_points (shift_id, recorded_at);
create index location_points_driver_recorded_idx on public.location_points (driver_id, recorded_at);

create table public.shift_audit_log (
  id bigint generated always as identity primary key,
  shift_id uuid not null,
  action text not null,
  reason text,
  actor_id uuid,
  db_role text not null,
  old_row jsonb,
  new_row jsonb,
  changed_at timestamptz not null default now()
);

create index shift_audit_log_shift_idx on public.shift_audit_log (shift_id, changed_at);

create or replace function private.app_timezone()
returns text
language sql
immutable
set search_path = ''
as $$
  select 'Asia/Jakarta'
$$;

create or replace function private.current_app_role()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select p.role
  from public.profiles p
  where p.id = (select auth.uid())
    and p.is_active
$$;

create or replace function private.policy_for(p_date date)
returns public.work_policies
language sql
stable
security definer
set search_path = ''
as $$
  select wp.*
  from public.work_policies wp
  where wp.effective_from <= p_date
  order by wp.effective_from desc
  limit 1
$$;

create or replace function private.resolve_event_time(p_device_at timestamptz, p_is_offline boolean)
returns timestamptz
language plpgsql
stable
set search_path = ''
as $$
begin
  if not p_is_offline then
    return now();
  end if;
  if p_device_at > now() + interval '5 minutes' then
    raise exception 'device_time_in_future' using errcode = '22008';
  end if;
  if p_device_at < now() - interval '7 days' then
    raise exception 'device_time_too_old' using errcode = '22008';
  end if;
  return p_device_at;
end;
$$;

create or replace function private.assert_no_overlap(
  p_driver_id uuid,
  p_start_at timestamptz,
  p_end_at timestamptz,
  p_exclude_id uuid
)
returns void
language plpgsql
stable
set search_path = ''
as $$
begin
  if exists (
    select 1
    from public.shifts s
    where s.driver_id = p_driver_id
      and s.id is distinct from p_exclude_id
      and not (s.end_at is null and s.flagged_incomplete_at is not null)
      and tstzrange(s.start_at, coalesce(s.end_at, 'infinity'::timestamptz))
          && tstzrange(p_start_at, coalesce(p_end_at, 'infinity'::timestamptz))
  ) then
    raise exception 'overlapping_shift' using errcode = '23P01';
  end if;
end;
$$;

create or replace function private.shifts_before_write()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.shift_date := (new.start_at at time zone private.app_timezone())::date;
  new.updated_at := now();
  return new;
end;
$$;

create trigger shifts_before_write
  before insert or update on public.shifts
  for each row execute function private.shifts_before_write();

create or replace function private.shifts_audit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_id uuid;
  v_old jsonb;
  v_new jsonb;
begin
  if tg_op = 'DELETE' then
    v_id := old.id;
    v_old := to_jsonb(old);
  else
    v_id := new.id;
    v_new := to_jsonb(new);
    if tg_op = 'UPDATE' then
      v_old := to_jsonb(old);
    end if;
  end if;

  insert into public.shift_audit_log (shift_id, action, reason, actor_id, db_role, old_row, new_row)
  values (
    v_id,
    coalesce(nullif(current_setting('chauffy.action', true), ''), lower(tg_op)),
    nullif(current_setting('chauffy.reason', true), ''),
    auth.uid(),
    coalesce(nullif(current_setting('role', true), 'none'), session_user),
    v_old,
    v_new
  );
  return null;
end;
$$;

create trigger shifts_audit
  after insert or update or delete on public.shifts
  for each row execute function private.shifts_audit();

create or replace function private.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_touch_updated_at
  before update on public.profiles
  for each row execute function private.touch_updated_at();

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', new.email, ''))
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

create or replace function private.start_shift(
  p_shift_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean,
  p_location_status text,
  p_lat double precision,
  p_lng double precision,
  p_accuracy_m real
)
returns public.shifts
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_shift public.shifts;
  v_open_id uuid;
  v_start timestamptz;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_shift_id is null or p_device_at is null or p_is_offline is null or p_location_status is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_shift from public.shifts where id = p_shift_id;
  if found then
    if v_shift.driver_id <> v_uid then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    return v_shift;
  end if;

  v_start := private.resolve_event_time(p_device_at, p_is_offline);

  select s.id into v_open_id
  from public.shifts s
  where s.driver_id = v_uid
    and s.end_at is null
    and s.flagged_incomplete_at is null;

  if found then
    raise exception 'open_shift_exists' using errcode = 'P0001', detail = v_open_id::text;
  end if;

  perform private.assert_no_overlap(v_uid, v_start, null, null);

  perform set_config('chauffy.action', 'start', true);
  insert into public.shifts (
    id, driver_id, shift_date, start_at, start_device_at, start_is_offline,
    start_location_status, start_lat, start_lng, start_accuracy_m
  )
  values (
    p_shift_id, v_uid, (v_start at time zone private.app_timezone())::date, v_start, p_device_at, p_is_offline,
    p_location_status, p_lat, p_lng, p_accuracy_m
  )
  returning * into v_shift;

  return v_shift;
end;
$$;

create or replace function private.end_shift(
  p_shift_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean,
  p_location_status text,
  p_lat double precision,
  p_lng double precision,
  p_accuracy_m real
)
returns public.shifts
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_shift public.shifts;
  v_end timestamptz;
  v_max_open_hours integer;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_shift_id is null or p_device_at is null or p_is_offline is null or p_location_status is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_shift from public.shifts where id = p_shift_id for update;
  if not found or v_shift.driver_id <> v_uid then
    raise exception 'shift_not_found' using errcode = 'P0002';
  end if;
  if v_shift.end_at is not null then
    return v_shift;
  end if;
  if v_shift.flagged_incomplete_at is not null then
    raise exception 'shift_flagged_incomplete' using errcode = 'P0001';
  end if;

  v_end := private.resolve_event_time(p_device_at, p_is_offline);
  if v_end <= v_shift.start_at then
    raise exception 'end_before_start' using errcode = '22008';
  end if;
  v_max_open_hours := coalesce((private.policy_for(v_shift.shift_date)).max_open_hours, 24);
  if v_end - v_shift.start_at > make_interval(hours => v_max_open_hours) then
    raise exception 'shift_too_long' using errcode = 'P0001';
  end if;

  perform set_config('chauffy.action', 'end', true);
  update public.shifts
  set end_at = v_end,
      end_device_at = p_device_at,
      end_is_offline = p_is_offline,
      end_received_at = now(),
      end_location_status = p_location_status,
      end_lat = p_lat,
      end_lng = p_lng,
      end_accuracy_m = p_accuracy_m
  where id = p_shift_id
  returning * into v_shift;

  return v_shift;
end;
$$;

create or replace function private.flag_shift_incomplete(p_shift_id uuid)
returns public.shifts
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_role text := private.current_app_role();
  v_shift public.shifts;
begin
  if v_role is null or v_role not in ('driver', 'admin') then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_shift_id is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_shift from public.shifts where id = p_shift_id for update;
  if not found or (v_role = 'driver' and v_shift.driver_id <> v_uid) then
    raise exception 'shift_not_found' using errcode = 'P0002';
  end if;
  if v_shift.end_at is not null or v_shift.flagged_incomplete_at is not null then
    return v_shift;
  end if;

  perform set_config('chauffy.action', 'flag_incomplete', true);
  update public.shifts
  set flagged_incomplete_at = now()
  where id = p_shift_id
  returning * into v_shift;

  return v_shift;
end;
$$;

create or replace function private.record_location_points(p_points jsonb)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_count integer;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_points is null or jsonb_typeof(p_points) <> 'array' then
    raise exception 'invalid_points' using errcode = '22023';
  end if;
  if jsonb_array_length(p_points) > 500 then
    raise exception 'too_many_points' using errcode = '22023';
  end if;

  with input as (
    select *
    from jsonb_to_recordset(p_points) as x(
      id uuid,
      shift_id uuid,
      recorded_at timestamptz,
      lat double precision,
      lng double precision,
      accuracy_m real,
      speed_mps real,
      heading_deg real
    )
  ),
  valid as (
    select i.*
    from input i
    join public.shifts s on s.id = i.shift_id and s.driver_id = v_uid
    where i.id is not null
      and i.recorded_at is not null
      and i.lat between -90 and 90
      and i.lng between -180 and 180
      and (i.accuracy_m is null or i.accuracy_m >= 0)
      and (i.speed_mps is null or i.speed_mps >= 0)
      and (i.heading_deg is null or (i.heading_deg >= 0 and i.heading_deg < 360))
      and i.recorded_at >= s.start_at - interval '5 minutes'
      and i.recorded_at <= coalesce(s.end_at, now()) + interval '5 minutes'
  ),
  inserted as (
    insert into public.location_points (
      id, shift_id, driver_id, recorded_at, lat, lng, accuracy_m, speed_mps, heading_deg
    )
    select v.id, v.shift_id, v_uid, v.recorded_at, v.lat, v.lng, v.accuracy_m, v.speed_mps, v.heading_deg
    from valid v
    on conflict (id) do nothing
    returning 1
  )
  select count(*) into v_count from inserted;

  return v_count;
end;
$$;

create or replace function private.correct_shift(
  p_shift_id uuid,
  p_start_at timestamptz,
  p_end_at timestamptz,
  p_reason text
)
returns public.shifts
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_shift public.shifts;
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if coalesce(btrim(p_reason), '') = '' then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  if p_shift_id is null or p_start_at is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if p_end_at is not null and p_end_at <= p_start_at then
    raise exception 'end_before_start' using errcode = '22008';
  end if;

  select * into v_shift from public.shifts where id = p_shift_id for update;
  if not found then
    raise exception 'shift_not_found' using errcode = 'P0002';
  end if;
  if p_end_at is null and v_shift.end_at is not null then
    raise exception 'cannot_reopen_shift' using errcode = 'P0001';
  end if;

  perform private.assert_no_overlap(v_shift.driver_id, p_start_at, p_end_at, p_shift_id);

  perform set_config('chauffy.action', 'correct', true);
  perform set_config('chauffy.reason', btrim(p_reason), true);
  update public.shifts
  set start_at = p_start_at,
      end_at = p_end_at,
      corrected_at = now(),
      corrected_by = auth.uid()
  where id = p_shift_id
  returning * into v_shift;

  return v_shift;
end;
$$;

create or replace function private.daily_summary(p_from date, p_to date)
returns table (
  driver_id uuid,
  driver_name text,
  shift_date date,
  is_weekend boolean,
  shift_count bigint,
  closed_count bigint,
  open_count bigint,
  incomplete_count bigint,
  corrected_count bigint,
  offline_count bigint,
  worked_seconds bigint,
  normal_seconds bigint,
  overtime_seconds bigint
)
language plpgsql
stable
set search_path = ''
as $$
#variable_conflict use_column
begin
  if p_from is null or p_to is null or p_to < p_from or p_to - p_from > 366 then
    raise exception 'invalid_range' using errcode = '22023';
  end if;

  return query
  with days as (
    select
      o.driver_id,
      o.driver_name,
      o.shift_date,
      count(*) as shift_count,
      count(*) filter (where o.state = 'closed') as closed_count,
      count(*) filter (where o.state = 'open') as open_count,
      count(*) filter (where o.state = 'incomplete') as incomplete_count,
      count(*) filter (where o.corrected_at is not null) as corrected_count,
      count(*) filter (where o.start_is_offline or coalesce(o.end_is_offline, false)) as offline_count,
      coalesce(sum(o.duration_seconds), 0)::bigint as worked_seconds
    from public.shift_overview o
    where o.shift_date between p_from and p_to
    group by o.driver_id, o.driver_name, o.shift_date
  )
  select
    d.driver_id,
    d.driver_name,
    d.shift_date,
    w.is_weekend,
    d.shift_count,
    d.closed_count,
    d.open_count,
    d.incomplete_count,
    d.corrected_count,
    d.offline_count,
    d.worked_seconds,
    case
      when pol.normal_daily_minutes is null then null
      when w.is_weekend and pol.weekend_is_overtime then 0::bigint
      else least(d.worked_seconds, pol.normal_daily_minutes::bigint * 60)
    end,
    case
      when pol.normal_daily_minutes is null then null
      when w.is_weekend and pol.weekend_is_overtime then d.worked_seconds
      else greatest(d.worked_seconds - pol.normal_daily_minutes::bigint * 60, 0)
    end
  from days d
  left join lateral private.policy_for(d.shift_date) pol on true
  cross join lateral (
    select extract(isodow from d.shift_date)::smallint = any (coalesce(pol.weekend_days, '{}'::smallint[])) as is_weekend
  ) w
  order by d.shift_date, d.driver_name;
end;
$$;

create view public.shift_overview
with (security_invoker = true)
as
select
  s.id,
  s.driver_id,
  p.full_name as driver_name,
  s.shift_date,
  s.start_at,
  s.end_at,
  s.start_is_offline,
  s.end_is_offline,
  s.start_location_status,
  s.start_lat,
  s.start_lng,
  s.end_location_status,
  s.end_lat,
  s.end_lng,
  s.flagged_incomplete_at,
  s.corrected_at,
  s.corrected_by,
  case
    when s.end_at is not null then 'closed'
    when s.flagged_incomplete_at is not null then 'incomplete'
    when now() - s.start_at >= make_interval(hours => coalesce(pol.max_open_hours, 24)) then 'incomplete'
    else 'open'
  end as state,
  case
    when s.end_at is not null then extract(epoch from s.end_at - s.start_at)::bigint
  end as duration_seconds
from public.shifts s
join public.profiles p on p.id = s.driver_id
left join lateral private.policy_for(s.shift_date) pol on true;

create or replace function public.start_shift(
  p_shift_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean,
  p_location_status text,
  p_lat double precision default null,
  p_lng double precision default null,
  p_accuracy_m real default null
)
returns public.shifts
language sql
security invoker
set search_path = ''
as $$
  select * from private.start_shift(p_shift_id, p_device_at, p_is_offline, p_location_status, p_lat, p_lng, p_accuracy_m)
$$;

create or replace function public.end_shift(
  p_shift_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean,
  p_location_status text,
  p_lat double precision default null,
  p_lng double precision default null,
  p_accuracy_m real default null
)
returns public.shifts
language sql
security invoker
set search_path = ''
as $$
  select * from private.end_shift(p_shift_id, p_device_at, p_is_offline, p_location_status, p_lat, p_lng, p_accuracy_m)
$$;

create or replace function public.flag_shift_incomplete(p_shift_id uuid)
returns public.shifts
language sql
security invoker
set search_path = ''
as $$
  select * from private.flag_shift_incomplete(p_shift_id)
$$;

create or replace function public.record_location_points(p_points jsonb)
returns integer
language sql
security invoker
set search_path = ''
as $$
  select private.record_location_points(p_points)
$$;

create or replace function public.correct_shift(
  p_shift_id uuid,
  p_start_at timestamptz,
  p_end_at timestamptz,
  p_reason text
)
returns public.shifts
language sql
security invoker
set search_path = ''
as $$
  select * from private.correct_shift(p_shift_id, p_start_at, p_end_at, p_reason)
$$;

create or replace function public.daily_summary(p_from date, p_to date)
returns table (
  driver_id uuid,
  driver_name text,
  shift_date date,
  is_weekend boolean,
  shift_count bigint,
  closed_count bigint,
  open_count bigint,
  incomplete_count bigint,
  corrected_count bigint,
  offline_count bigint,
  worked_seconds bigint,
  normal_seconds bigint,
  overtime_seconds bigint
)
language sql
stable
security invoker
set search_path = ''
as $$
  select * from private.daily_summary(p_from, p_to)
$$;

alter table public.profiles enable row level security;
alter table public.work_policies enable row level security;
alter table public.shifts enable row level security;
alter table public.location_points enable row level security;
alter table public.shift_audit_log enable row level security;

create policy profiles_select on public.profiles
  for select to authenticated
  using (
    id = (select auth.uid())
    or (select private.current_app_role()) in ('director', 'admin')
  );

create policy work_policies_select on public.work_policies
  for select to authenticated
  using ((select private.current_app_role()) is not null);

create policy shifts_select on public.shifts
  for select to authenticated
  using (
    (select private.current_app_role()) in ('director', 'admin')
    or (driver_id = (select auth.uid()) and (select private.current_app_role()) = 'driver')
  );

create policy location_points_select on public.location_points
  for select to authenticated
  using (
    (select private.current_app_role()) in ('director', 'admin')
    or (driver_id = (select auth.uid()) and (select private.current_app_role()) = 'driver')
  );

create policy shift_audit_log_select on public.shift_audit_log
  for select to authenticated
  using ((select private.current_app_role()) = 'admin');

revoke all on table
  public.profiles,
  public.work_policies,
  public.shifts,
  public.location_points,
  public.shift_audit_log,
  public.shift_overview
from public, anon, authenticated;

grant select on table
  public.profiles,
  public.work_policies,
  public.shifts,
  public.location_points,
  public.shift_audit_log,
  public.shift_overview
to authenticated;

revoke all on all functions in schema private from public, anon, authenticated;

grant execute on function private.current_app_role() to authenticated;
grant execute on function private.policy_for(date) to authenticated;
grant execute on function private.daily_summary(date, date) to authenticated;
grant execute on function private.start_shift(uuid, timestamptz, boolean, text, double precision, double precision, real) to authenticated;
grant execute on function private.end_shift(uuid, timestamptz, boolean, text, double precision, double precision, real) to authenticated;
grant execute on function private.flag_shift_incomplete(uuid) to authenticated;
grant execute on function private.record_location_points(jsonb) to authenticated;
grant execute on function private.correct_shift(uuid, timestamptz, timestamptz, text) to authenticated;

revoke all on function public.start_shift(uuid, timestamptz, boolean, text, double precision, double precision, real) from public, anon;
revoke all on function public.end_shift(uuid, timestamptz, boolean, text, double precision, double precision, real) from public, anon;
revoke all on function public.flag_shift_incomplete(uuid) from public, anon;
revoke all on function public.record_location_points(jsonb) from public, anon;
revoke all on function public.correct_shift(uuid, timestamptz, timestamptz, text) from public, anon;
revoke all on function public.daily_summary(date, date) from public, anon;

grant execute on function public.start_shift(uuid, timestamptz, boolean, text, double precision, double precision, real) to authenticated;
grant execute on function public.end_shift(uuid, timestamptz, boolean, text, double precision, double precision, real) to authenticated;
grant execute on function public.flag_shift_incomplete(uuid) to authenticated;
grant execute on function public.record_location_points(jsonb) to authenticated;
grant execute on function public.correct_shift(uuid, timestamptz, timestamptz, text) to authenticated;
grant execute on function public.daily_summary(date, date) to authenticated;

insert into public.work_policies (effective_from, normal_daily_minutes, weekend_days, weekend_is_overtime, max_open_hours, note)
values ('2000-01-01', null, '{6,7}', false, 24, 'Initial policy: overtime not calculated yet');
