create table public.pickup_arrivals (
  id uuid primary key,
  driver_id uuid not null references public.profiles (id),
  arrived_at timestamptz not null,
  arrived_device_at timestamptz not null,
  is_offline boolean not null,
  received_at timestamptz not null default now(),
  location_status text not null,
  lat double precision,
  lng double precision,
  accuracy_m real,
  shift_id uuid unique references public.shifts (id) on delete set null,
  cancelled_at timestamptz,
  cancelled_by uuid references public.profiles (id),
  cancel_reason text,
  created_at timestamptz not null default now(),
  constraint pickup_arrivals_location_status_check check (location_status in ('ok', 'denied', 'unavailable')),
  constraint pickup_arrivals_coords_check check ((location_status = 'ok') = (lat is not null and lng is not null)),
  constraint pickup_arrivals_lat_check check (lat between -90 and 90),
  constraint pickup_arrivals_lng_check check (lng between -180 and 180),
  constraint pickup_arrivals_accuracy_check check (accuracy_m >= 0),
  constraint pickup_arrivals_cancel_check check (
    (cancelled_at is null and cancelled_by is null and cancel_reason is null)
    or (
      cancelled_at is not null
      and shift_id is null
      and cancel_reason in ('driver', 'admin', 'superseded', 'request_cancelled', 'expired')
    )
  )
);

create unique index pickup_arrivals_one_open_per_driver
  on public.pickup_arrivals (driver_id)
  where shift_id is null and cancelled_at is null;
create index pickup_arrivals_driver_arrived_idx on public.pickup_arrivals (driver_id, arrived_at desc);

alter table public.pickup_requests
  add column arrived_at timestamptz,
  add column arrival_id uuid references public.pickup_arrivals (id);

alter table public.pickup_requests
  drop constraint pickup_requests_status_check,
  drop constraint pickup_requests_state_check;

alter table public.pickup_requests
  add constraint pickup_requests_status_check check (status in ('pending', 'arrived', 'cancelled', 'fulfilled')),
  add constraint pickup_requests_arrival_check check ((arrived_at is null) = (arrival_id is null)),
  add constraint pickup_requests_state_check check (
    (status = 'pending' and arrival_id is null and cancelled_at is null and fulfilled_at is null and fulfilled_shift_id is null)
    or (status = 'arrived' and arrival_id is not null and cancelled_at is null and fulfilled_at is null and fulfilled_shift_id is null)
    or (status = 'cancelled' and cancelled_at is not null and fulfilled_at is null and fulfilled_shift_id is null)
    or (status = 'fulfilled' and fulfilled_at is not null and cancelled_at is null and fulfilled_shift_id is not null)
  );

drop index public.pickup_requests_one_pending_per_requester;
drop index public.pickup_requests_pending_idx;

create unique index pickup_requests_one_open_per_requester
  on public.pickup_requests (requested_by)
  where status in ('pending', 'arrived');
create index pickup_requests_open_idx
  on public.pickup_requests (created_at)
  where status in ('pending', 'arrived');
create index pickup_requests_arrival_idx
  on public.pickup_requests (arrival_id)
  where arrival_id is not null;

alter table public.notification_outbox
  drop constraint notification_outbox_event_check;

alter table public.notification_outbox
  add constraint notification_outbox_event_check
  check (event in ('pickup_started', 'pickup_requested', 'pickup_cancelled', 'driver_arrived'));

create or replace function private.request_pickup(p_request_id uuid, p_note text)
returns public.pickup_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_request public.pickup_requests;
  v_note text := nullif(btrim(p_note), '');
  v_open_id uuid;
begin
  if private.current_app_role() is distinct from 'director' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_request_id is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if char_length(v_note) > 500 then
    raise exception 'note_too_long' using errcode = '22023';
  end if;

  select * into v_request from public.pickup_requests where id = p_request_id;
  if found then
    if v_request.requested_by <> v_uid then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    return v_request;
  end if;

  select r.id into v_open_id
  from public.pickup_requests r
  where r.requested_by = v_uid
    and r.status in ('pending', 'arrived');

  if found then
    raise exception 'pickup_already_requested' using errcode = 'P0001', detail = v_open_id::text;
  end if;

  insert into public.pickup_requests (id, requested_by, note)
  values (p_request_id, v_uid, v_note)
  returning * into v_request;

  return v_request;
end;
$$;

create or replace function private.cancel_pickup_request(p_request_id uuid)
returns public.pickup_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_role text := private.current_app_role();
  v_request public.pickup_requests;
begin
  if v_role is null or v_role not in ('director', 'admin') then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_request_id is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_request from public.pickup_requests where id = p_request_id for update;
  if not found then
    raise exception 'request_not_found' using errcode = 'P0002';
  end if;
  if v_role = 'director' and v_request.requested_by <> v_uid then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_request.status = 'cancelled' then
    return v_request;
  end if;
  if v_request.status not in ('pending', 'arrived') then
    raise exception 'request_not_pending' using errcode = 'P0001';
  end if;

  update public.pickup_requests
  set status = 'cancelled', cancelled_at = now()
  where id = p_request_id
  returning * into v_request;

  if v_request.arrival_id is not null then
    update public.pickup_arrivals
    set cancelled_at = now(),
        cancelled_by = v_uid,
        cancel_reason = 'request_cancelled'
    where id = v_request.arrival_id
      and shift_id is null
      and cancelled_at is null;
  end if;

  return v_request;
end;
$$;

create or replace function private.arrive_at_pickup(
  p_arrival_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean,
  p_location_status text,
  p_lat double precision,
  p_lng double precision,
  p_accuracy_m real
)
returns public.pickup_arrivals
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_arrival public.pickup_arrivals;
  v_request public.pickup_requests;
  v_open_shift_id uuid;
  v_at timestamptz;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_arrival_id is null or p_device_at is null or p_is_offline is null or p_location_status is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  perform 1 from public.profiles where id = v_uid for update;

  select * into v_arrival from public.pickup_arrivals where id = p_arrival_id;
  if found then
    if v_arrival.driver_id <> v_uid then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    return v_arrival;
  end if;

  v_at := private.resolve_event_time(p_device_at, p_is_offline);

  select s.id into v_open_shift_id
  from public.shifts s
  where s.driver_id = v_uid
    and s.end_at is null
    and s.flagged_incomplete_at is null;

  if found then
    raise exception 'open_shift_exists' using errcode = 'P0001', detail = v_open_shift_id::text;
  end if;

  with superseded as (
    update public.pickup_arrivals a
    set cancelled_at = now(),
        cancelled_by = v_uid,
        cancel_reason = 'superseded'
    where a.driver_id = v_uid
      and a.shift_id is null
      and a.cancelled_at is null
    returning a.id
  )
  update public.pickup_requests r
  set status = 'pending',
      arrived_at = null,
      arrival_id = null
  from superseded
  where r.arrival_id = superseded.id
    and r.status = 'arrived';

  insert into public.pickup_arrivals (
    id, driver_id, arrived_at, arrived_device_at, is_offline,
    location_status, lat, lng, accuracy_m
  )
  values (
    p_arrival_id, v_uid, v_at, p_device_at, p_is_offline,
    p_location_status, p_lat, p_lng, p_accuracy_m
  )
  returning * into v_arrival;

  select * into v_request
  from public.pickup_requests r
  where r.status = 'pending'
    and r.created_at <= v_at
  order by r.created_at
  limit 1
  for update;

  if v_request.id is not null then
    update public.pickup_requests
    set status = 'arrived',
        arrived_at = v_at,
        arrival_id = v_arrival.id
    where id = v_request.id;
  end if;

  insert into public.notification_outbox (event, channel, recipient_id, payload)
  select
    'driver_arrived',
    c.channel,
    p.id,
    jsonb_build_object(
      'arrival_id', v_arrival.id,
      'request_id', v_request.id,
      'driver_id', v_uid,
      'driver_name', d.full_name,
      'arrived_at', v_arrival.arrived_at,
      'is_offline', v_arrival.is_offline,
      'lat', v_arrival.lat,
      'lng', v_arrival.lng
    )
  from public.profiles p
  cross join (select full_name from public.profiles where id = v_uid) d
  cross join (values ('whatsapp'), ('push')) as c (channel)
  where p.role = 'director'
    and p.is_active
    and (v_request.id is null or p.id = v_request.requested_by)
    and (
      (c.channel = 'whatsapp' and p.whatsapp_number is not null)
      or (c.channel = 'push' and exists (select 1 from public.push_tokens t where t.user_id = p.id))
    );

  return v_arrival;
end;
$$;

create or replace function private.cancel_arrival(p_arrival_id uuid)
returns public.pickup_arrivals
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_role text := private.current_app_role();
  v_arrival public.pickup_arrivals;
begin
  if v_role is null or v_role not in ('driver', 'admin') then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_arrival_id is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_arrival from public.pickup_arrivals where id = p_arrival_id for update;
  if not found or (v_role = 'driver' and v_arrival.driver_id <> v_uid) then
    raise exception 'arrival_not_found' using errcode = 'P0002';
  end if;
  if v_arrival.cancelled_at is not null then
    return v_arrival;
  end if;
  if v_arrival.shift_id is not null then
    raise exception 'arrival_already_started' using errcode = 'P0001';
  end if;

  update public.pickup_arrivals
  set cancelled_at = now(),
      cancelled_by = v_uid,
      cancel_reason = v_role
  where id = p_arrival_id
  returning * into v_arrival;

  update public.pickup_requests
  set status = 'pending',
      arrived_at = null,
      arrival_id = null
  where arrival_id = p_arrival_id
    and status = 'arrived';

  return v_arrival;
end;
$$;

create or replace function private.on_shift_started()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_max_open_hours integer := coalesce((private.policy_for(new.shift_date)).max_open_hours, 24);
begin
  update public.pickup_arrivals a
  set shift_id = new.id
  where a.id = (
    select a2.id
    from public.pickup_arrivals a2
    where a2.driver_id = new.driver_id
      and a2.shift_id is null
      and a2.cancelled_at is null
      and a2.arrived_at <= new.start_at
      and a2.arrived_at > new.start_at - make_interval(hours => v_max_open_hours)
    order by a2.arrived_at desc
    limit 1
  );

  update public.pickup_arrivals a
  set cancelled_at = now(),
      cancel_reason = 'expired'
  where a.driver_id = new.driver_id
    and a.shift_id is null
    and a.cancelled_at is null;

  update public.pickup_requests
  set status = 'fulfilled',
      fulfilled_at = now(),
      fulfilled_shift_id = new.id
  where status in ('pending', 'arrived')
    and created_at <= new.start_at;

  return null;
end;
$$;

create or replace function private.on_pickup_request_changed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event text;
begin
  if tg_op = 'INSERT' then
    v_event := 'pickup_requested';
  elsif new.status = 'cancelled' and old.status in ('pending', 'arrived') then
    v_event := 'pickup_cancelled';
  else
    return null;
  end if;

  insert into public.notification_outbox (event, channel, recipient_id, payload)
  select
    v_event,
    'push',
    p.id,
    jsonb_build_object(
      'request_id', new.id,
      'requester_name', r.full_name,
      'note', new.note,
      'created_at', new.created_at
    )
  from public.profiles p
  cross join (select full_name from public.profiles where id = new.requested_by) r
  where p.role = 'driver'
    and p.is_active;

  return null;
end;
$$;

create or replace view public.shift_overview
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
  end as duration_seconds,
  a.arrived_at,
  case
    when a.arrived_at is not null then greatest(extract(epoch from s.start_at - a.arrived_at), 0)::bigint
  end as wait_seconds
from public.shifts s
join public.profiles p on p.id = s.driver_id
left join public.pickup_arrivals a on a.shift_id = s.id
left join lateral private.policy_for(s.shift_date) pol on true;

drop function public.daily_summary(date, date);
drop function private.daily_summary(date, date);

create function private.daily_summary(p_from date, p_to date)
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
  overtime_seconds bigint,
  waiting_seconds bigint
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
      coalesce(sum(o.duration_seconds), 0)::bigint as worked_seconds,
      coalesce(sum(o.wait_seconds), 0)::bigint as waiting_seconds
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
    end,
    d.waiting_seconds
  from days d
  left join lateral private.policy_for(d.shift_date) pol on true
  cross join lateral (
    select extract(isodow from d.shift_date)::smallint = any (coalesce(pol.weekend_days, '{}'::smallint[])) as is_weekend
  ) w
  order by d.shift_date, d.driver_name;
end;
$$;

create function public.daily_summary(p_from date, p_to date)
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
  overtime_seconds bigint,
  waiting_seconds bigint
)
language sql
stable
security invoker
set search_path = ''
as $$
  select * from private.daily_summary(p_from, p_to)
$$;

create or replace function public.arrive_at_pickup(
  p_arrival_id uuid,
  p_device_at timestamptz,
  p_is_offline boolean,
  p_location_status text,
  p_lat double precision default null,
  p_lng double precision default null,
  p_accuracy_m real default null
)
returns public.pickup_arrivals
language sql
security invoker
set search_path = ''
as $$
  select * from private.arrive_at_pickup(p_arrival_id, p_device_at, p_is_offline, p_location_status, p_lat, p_lng, p_accuracy_m)
$$;

create or replace function public.cancel_arrival(p_arrival_id uuid)
returns public.pickup_arrivals
language sql
security invoker
set search_path = ''
as $$
  select * from private.cancel_arrival(p_arrival_id)
$$;

alter table public.pickup_arrivals enable row level security;

create policy pickup_arrivals_select on public.pickup_arrivals
  for select to authenticated
  using (
    (select private.current_app_role()) in ('director', 'admin')
    or (driver_id = (select auth.uid()) and (select private.current_app_role()) = 'driver')
  );

revoke all on table public.pickup_arrivals from public, anon, authenticated;
grant select on table public.pickup_arrivals to authenticated;

revoke all on all functions in schema private from public, anon, authenticated;

grant execute on function private.current_app_role() to authenticated;
grant execute on function private.policy_for(date) to authenticated;
grant execute on function private.daily_summary(date, date) to authenticated;
grant execute on function private.start_shift(uuid, timestamptz, boolean, text, double precision, double precision, real) to authenticated;
grant execute on function private.end_shift(uuid, timestamptz, boolean, text, double precision, double precision, real) to authenticated;
grant execute on function private.flag_shift_incomplete(uuid) to authenticated;
grant execute on function private.record_location_points(jsonb) to authenticated;
grant execute on function private.correct_shift(uuid, timestamptz, timestamptz, text) to authenticated;
grant execute on function private.request_pickup(uuid, text) to authenticated;
grant execute on function private.cancel_pickup_request(uuid) to authenticated;
grant execute on function private.register_push_token(text, text) to authenticated;
grant execute on function private.unregister_push_token(text) to authenticated;
grant execute on function private.set_my_language(text) to authenticated;
grant execute on function private.arrive_at_pickup(uuid, timestamptz, boolean, text, double precision, double precision, real) to authenticated;
grant execute on function private.cancel_arrival(uuid) to authenticated;
grant execute on function private.claim_notifications(bigint[], integer) to service_role;
grant execute on function private.complete_notification(bigint, text, text, text[]) to service_role;

revoke all on function public.daily_summary(date, date) from public, anon;
revoke all on function public.arrive_at_pickup(uuid, timestamptz, boolean, text, double precision, double precision, real) from public, anon;
revoke all on function public.cancel_arrival(uuid) from public, anon;

grant execute on function public.daily_summary(date, date) to authenticated;
grant execute on function public.arrive_at_pickup(uuid, timestamptz, boolean, text, double precision, double precision, real) to authenticated;
grant execute on function public.cancel_arrival(uuid) to authenticated;

alter publication supabase_realtime add table public.pickup_arrivals;
