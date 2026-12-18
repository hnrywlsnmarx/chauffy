create table public.rest_days (
  id uuid primary key,
  driver_id uuid not null references public.profiles (id),
  rest_date date not null,
  rested_at timestamptz not null default now(),
  device_at timestamptz not null,
  status text not null default 'active',
  cancelled_at timestamptz,
  cancelled_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint rest_days_status_check check (status in ('active', 'cancelled')),
  constraint rest_days_cancel_fields_check check (
    (status = 'active' and cancelled_at is null and cancelled_by is null)
    or (status = 'cancelled' and cancelled_at is not null)
  )
);

create unique index rest_days_one_active_per_day
  on public.rest_days (driver_id, rest_date)
  where status = 'active';

create index rest_days_rest_date_idx on public.rest_days (rest_date);

alter table public.rest_days enable row level security;

create policy rest_days_select on public.rest_days
  for select to authenticated
  using (
    (select private.current_app_role()) in ('director', 'admin')
    or (driver_id = (select auth.uid()) and (select private.current_app_role()) = 'driver')
  );

revoke all on table public.rest_days from public, anon, authenticated;
grant select on table public.rest_days to authenticated;

create trigger rest_days_guard_feature
  before insert on public.rest_days
  for each row execute function private.guard_feature_enabled('attendance');

alter table public.notification_outbox
  drop constraint notification_outbox_event_check;
alter table public.notification_outbox
  add constraint notification_outbox_event_check
  check (event in (
    'pickup_started', 'pickup_requested', 'pickup_cancelled', 'driver_arrived', 'arrival_cancelled',
    'leave_requested', 'leave_cancelled', 'rest_marked', 'rest_cancelled'
  ));

create or replace function private.today_rest_status()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_date date := (now() at time zone private.app_timezone())::date;
  v_rest_id uuid;
  v_rested_at timestamptz;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  select r.id, r.rested_at into v_rest_id, v_rested_at
  from public.rest_days r
  where r.driver_id = v_uid and r.rest_date = v_date and r.status = 'active';

  return jsonb_build_object(
    'rest_id', v_rest_id,
    'rested_at', v_rested_at,
    'rest_date', v_date,
    'is_working_day', private.leave_working_days(v_date, v_date) = 1,
    'on_leave', exists (
      select 1
      from public.leave_requests l
      where l.driver_id = v_uid
        and l.status = 'active'
        and v_date between l.start_date and l.end_date
    )
  );
end;
$$;

create or replace function private.mark_rest(
  p_rest_id uuid,
  p_device_at timestamptz
)
returns public.rest_days
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.rest_days;
  v_date date;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_rest_id is null or p_device_at is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_row from public.rest_days where id = p_rest_id;
  if found then
    if v_row.driver_id <> v_uid then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    return v_row;
  end if;

  perform 1 from public.profiles p where p.id = v_uid for update;

  v_date := (now() at time zone private.app_timezone())::date;

  if private.leave_working_days(v_date, v_date) = 0 then
    raise exception 'rest_not_working_day' using errcode = 'P0001';
  end if;
  if exists (
    select 1 from public.attendance a
    where a.driver_id = v_uid and a.work_date = v_date
  ) then
    raise exception 'already_clocked_in' using errcode = 'P0001';
  end if;
  if exists (
    select 1 from public.leave_requests l
    where l.driver_id = v_uid
      and l.status = 'active'
      and v_date between l.start_date and l.end_date
  ) then
    raise exception 'rest_on_leave' using errcode = 'P0001';
  end if;
  if exists (
    select 1 from public.rest_days r
    where r.driver_id = v_uid and r.rest_date = v_date and r.status = 'active'
  ) then
    raise exception 'already_rested' using errcode = 'P0001';
  end if;

  insert into public.rest_days (id, driver_id, rest_date, rested_at, device_at)
  values (p_rest_id, v_uid, v_date, now(), p_device_at)
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function private.cancel_rest(p_rest_id uuid)
returns public.rest_days
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_row public.rest_days;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_rest_id is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_row from public.rest_days where id = p_rest_id for update;
  if not found then
    raise exception 'rest_not_found' using errcode = 'P0002';
  end if;
  if v_row.driver_id <> v_uid then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_row.status = 'cancelled' then
    return v_row;
  end if;
  if v_row.rest_date <> (now() at time zone private.app_timezone())::date then
    raise exception 'rest_not_today' using errcode = 'P0001';
  end if;

  update public.rest_days
  set status = 'cancelled',
      cancelled_at = now(),
      cancelled_by = v_uid,
      updated_at = now()
  where id = p_rest_id
  returning * into v_row;

  return v_row;
end;
$$;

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

  perform 1 from public.profiles p where p.id = v_uid for update;

  v_at := private.resolve_event_time(p_device_at, p_is_offline);
  v_date := (v_at at time zone private.app_timezone())::date;

  if exists (
    select 1 from public.rest_days r
    where r.driver_id = v_uid and r.rest_date = v_date and r.status = 'active'
  ) then
    raise exception 'rested_today' using errcode = 'P0001';
  end if;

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

create or replace function private.on_rest_day_changed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event text;
  v_payload jsonb;
begin
  if tg_op = 'INSERT' and new.status = 'active' then
    v_event := 'rest_marked';
  elsif tg_op = 'UPDATE' and new.status = 'cancelled' and old.status = 'active' then
    v_event := 'rest_cancelled';
  else
    return null;
  end if;

  select jsonb_build_object(
    'rest_id', new.id,
    'driver_id', new.driver_id,
    'driver_name', d.full_name,
    'rest_date', new.rest_date,
    'rested_at', new.rested_at,
    'cancelled_at', new.cancelled_at
  )
  into v_payload
  from public.profiles d
  where d.id = new.driver_id;

  insert into public.notification_outbox (event, channel, recipient_id, payload)
  select v_event, ch.channel, p.id, v_payload
  from public.profiles p
  cross join (values ('whatsapp'), ('push')) as ch (channel)
  where p.is_active
    and p.role = 'director'
    and (ch.channel = 'push' or p.whatsapp_number is not null);

  return null;
end;
$$;

create trigger rest_days_notify
  after insert or update of status on public.rest_days
  for each row execute function private.on_rest_day_changed();

create or replace function public.today_rest_status()
returns jsonb
language sql
stable
security invoker
set search_path = ''
as $$
  select private.today_rest_status()
$$;

create or replace function public.mark_rest(
  p_rest_id uuid,
  p_device_at timestamptz
)
returns public.rest_days
language sql
security invoker
set search_path = ''
as $$
  select * from private.mark_rest(p_rest_id, p_device_at)
$$;

create or replace function public.cancel_rest(p_rest_id uuid)
returns public.rest_days
language sql
security invoker
set search_path = ''
as $$
  select * from private.cancel_rest(p_rest_id)
$$;

revoke all on function private.today_rest_status() from public, anon, authenticated;
revoke all on function private.mark_rest(uuid, timestamptz) from public, anon, authenticated;
revoke all on function private.cancel_rest(uuid) from public, anon, authenticated;
revoke all on function private.on_rest_day_changed() from public, anon, authenticated;

grant execute on function private.today_rest_status() to authenticated;
grant execute on function private.mark_rest(uuid, timestamptz) to authenticated;
grant execute on function private.cancel_rest(uuid) to authenticated;

revoke all on function public.today_rest_status() from public, anon;
revoke all on function public.mark_rest(uuid, timestamptz) from public, anon;
revoke all on function public.cancel_rest(uuid) from public, anon;

grant execute on function public.today_rest_status() to authenticated;
grant execute on function public.mark_rest(uuid, timestamptz) to authenticated;
grant execute on function public.cancel_rest(uuid) to authenticated;

notify pgrst, 'reload schema';
