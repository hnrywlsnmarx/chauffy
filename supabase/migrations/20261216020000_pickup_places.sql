create table public.pickup_places (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  lat double precision not null,
  lng double precision not null,
  radius_m integer not null default 150,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  created_by uuid references public.profiles (id) on delete set null default auth.uid(),
  constraint pickup_places_name_check check (char_length(btrim(name)) between 1 and 80),
  constraint pickup_places_lat_check check (lat between -90 and 90),
  constraint pickup_places_lng_check check (lng between -180 and 180),
  constraint pickup_places_radius_check check (radius_m between 20 and 2000)
);

create index pickup_places_active_idx on public.pickup_places (is_active);

alter table public.pickup_arrivals
  add column place_id uuid references public.pickup_places (id) on delete set null,
  add column place_name text;

create index pickup_arrivals_place_idx on public.pickup_arrivals (place_id);

create or replace function private.distance_m(
  p_lat1 double precision,
  p_lng1 double precision,
  p_lat2 double precision,
  p_lng2 double precision
)
returns double precision
language sql
immutable
parallel safe
set search_path = ''
as $$
  select 2 * 6371000 * asin(least(1, sqrt(
    power(sin(radians(p_lat2 - p_lat1) / 2), 2)
    + cos(radians(p_lat1)) * cos(radians(p_lat2)) * power(sin(radians(p_lng2 - p_lng1) / 2), 2)
  )))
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
  v_place_id uuid;
  v_place_name text;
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

  if p_lat is not null and p_lng is not null then
    select pp.id, pp.name into v_place_id, v_place_name
    from public.pickup_places pp
    where pp.is_active
      and private.distance_m(p_lat, p_lng, pp.lat, pp.lng) <= pp.radius_m
    order by private.distance_m(p_lat, p_lng, pp.lat, pp.lng), pp.name
    limit 1;
  end if;

  insert into public.pickup_arrivals (
    id, driver_id, arrived_at, arrived_device_at, is_offline,
    location_status, lat, lng, accuracy_m, place_id, place_name
  )
  values (
    p_arrival_id, v_uid, v_at, p_device_at, p_is_offline,
    p_location_status, p_lat, p_lng, p_accuracy_m, v_place_id, v_place_name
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
      'lng', v_arrival.lng,
      'place_name', v_arrival.place_name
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

alter table public.pickup_places enable row level security;

create policy pickup_places_select on public.pickup_places
  for select to authenticated
  using ((select private.current_app_role()) is not null);

create policy pickup_places_insert on public.pickup_places
  for insert to authenticated
  with check ((select private.current_app_role()) = 'admin');

create policy pickup_places_update on public.pickup_places
  for update to authenticated
  using ((select private.current_app_role()) = 'admin')
  with check ((select private.current_app_role()) = 'admin');

create policy pickup_places_delete on public.pickup_places
  for delete to authenticated
  using ((select private.current_app_role()) = 'admin');

revoke all on table public.pickup_places from public, anon, authenticated;
grant select, insert, update, delete on table public.pickup_places to authenticated;

revoke all on function private.distance_m(double precision, double precision, double precision, double precision) from public, anon, authenticated;
