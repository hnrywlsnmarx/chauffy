create table public.leave_types (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name_en text not null,
  name_id text not null,
  name_it text not null,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  created_by uuid references public.profiles (id) on delete set null default auth.uid(),
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id) on delete set null,
  constraint leave_types_code_check check (code ~ '^[a-z][a-z0-9_]{1,39}$'),
  constraint leave_types_name_en_check check (char_length(btrim(name_en)) between 1 and 60),
  constraint leave_types_name_id_check check (char_length(btrim(name_id)) between 1 and 60),
  constraint leave_types_name_it_check check (char_length(btrim(name_it)) between 1 and 60)
);

insert into public.leave_types (code, name_en, name_id, name_it, sort_order, created_by)
values
  ('annual', 'Annual leave', 'Cuti tahunan', 'Ferie', 10, null),
  ('sick', 'Sick leave', 'Sakit', 'Malattia', 20, null),
  ('personal', 'Personal leave', 'Izin pribadi', 'Permesso personale', 30, null),
  ('other', 'Other', 'Lainnya', 'Altro', 40, null)
on conflict (code) do nothing;

create table public.leave_requests (
  id uuid primary key,
  driver_id uuid not null references public.profiles (id),
  leave_type_id uuid not null references public.leave_types (id) on delete restrict,
  start_date date not null,
  end_date date not null,
  reason text not null,
  status text not null default 'active',
  created_at timestamptz not null default now(),
  created_by uuid references public.profiles (id) on delete set null default auth.uid(),
  cancelled_at timestamptz,
  cancelled_by uuid references public.profiles (id) on delete set null,
  cancel_reason text,
  constraint leave_requests_status_check check (status in ('active', 'cancelled')),
  constraint leave_requests_range_check check (end_date >= start_date and end_date - start_date <= 59),
  constraint leave_requests_reason_check check (char_length(btrim(reason)) between 1 and 500),
  constraint leave_requests_cancel_reason_check check (cancel_reason is null or char_length(btrim(cancel_reason)) between 1 and 500),
  constraint leave_requests_cancel_fields_check check (
    (status = 'active' and cancelled_at is null and cancelled_by is null and cancel_reason is null)
    or (status = 'cancelled' and cancelled_at is not null)
  )
);

create index leave_requests_driver_range_idx on public.leave_requests (driver_id, start_date, end_date);
create index leave_requests_range_idx on public.leave_requests (start_date, end_date);

alter table public.leave_types enable row level security;
alter table public.leave_requests enable row level security;

create policy leave_types_select on public.leave_types
  for select to authenticated
  using ((select private.current_app_role()) is not null);

create policy leave_requests_select on public.leave_requests
  for select to authenticated
  using (
    (select private.current_app_role()) in ('director', 'admin')
    or (driver_id = (select auth.uid()) and (select private.current_app_role()) = 'driver')
  );

revoke all on table public.leave_types, public.leave_requests from public, anon, authenticated;
grant select on table public.leave_types, public.leave_requests to authenticated;

create or replace view public.leave_log
with (security_invoker = true)
as
select
  r.id,
  r.driver_id,
  d.full_name as driver_name,
  r.leave_type_id,
  t.code as leave_type_code,
  t.name_en as leave_type_name_en,
  t.name_id as leave_type_name_id,
  t.name_it as leave_type_name_it,
  r.start_date,
  r.end_date,
  r.end_date - r.start_date + 1 as day_count,
  r.reason,
  r.status,
  r.created_at,
  r.cancelled_at,
  r.cancelled_by,
  c.full_name as cancelled_by_name,
  r.cancel_reason,
  r.status = 'active'
    and r.start_date > (now() at time zone 'Asia/Jakarta')::date as driver_can_cancel
from public.leave_requests r
join public.profiles d on d.id = r.driver_id
join public.leave_types t on t.id = r.leave_type_id
left join public.profiles c on c.id = r.cancelled_by;

revoke all on table public.leave_log from public, anon, authenticated;
grant select on table public.leave_log to authenticated;

alter table public.feature_settings drop constraint feature_settings_key_check;
alter table public.feature_settings
  add constraint feature_settings_key_check
  check (feature_key in ('arrival', 'attendance', 'pickup_request', 'trip_log', 'attendance_summary', 'leave'));

insert into public.feature_settings (feature_key)
values ('attendance_summary'), ('leave')
on conflict (feature_key) do nothing;

create trigger leave_requests_guard_feature
  before insert on public.leave_requests
  for each row execute function private.guard_feature_enabled('leave');

alter table public.notification_outbox
  drop constraint notification_outbox_event_check;
alter table public.notification_outbox
  add constraint notification_outbox_event_check
  check (event in (
    'pickup_started', 'pickup_requested', 'pickup_cancelled', 'driver_arrived', 'arrival_cancelled',
    'leave_requested', 'leave_cancelled'
  ));

create or replace function private.request_leave(
  p_request_id uuid,
  p_leave_type_id uuid,
  p_start_date date,
  p_end_date date,
  p_reason text
)
returns public.leave_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_today date := (now() at time zone private.app_timezone())::date;
  v_reason text := nullif(btrim(coalesce(p_reason, '')), '');
  v_row public.leave_requests;
begin
  if private.current_app_role() is distinct from 'driver' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_request_id is null or p_leave_type_id is null or p_start_date is null or p_end_date is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  select * into v_row from public.leave_requests where id = p_request_id;
  if found then
    if v_row.driver_id <> v_uid then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    return v_row;
  end if;

  if v_reason is null then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  if char_length(v_reason) > 500 then
    raise exception 'reason_too_long' using errcode = '22023';
  end if;
  if p_end_date < p_start_date then
    raise exception 'leave_end_before_start' using errcode = '22023';
  end if;
  if p_end_date - p_start_date > 59 then
    raise exception 'leave_too_long' using errcode = '22023';
  end if;
  if p_start_date < v_today - 7 then
    raise exception 'leave_too_far_back' using errcode = '22023';
  end if;
  if p_start_date > v_today + 365 then
    raise exception 'leave_too_far_ahead' using errcode = '22023';
  end if;
  if not exists (
    select 1 from public.leave_types t where t.id = p_leave_type_id and t.is_active
  ) then
    raise exception 'invalid_leave_type' using errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(hashtext('leave_requests:' || v_uid::text));

  if exists (
    select 1
    from public.leave_requests r
    where r.driver_id = v_uid
      and r.status = 'active'
      and r.start_date <= p_end_date
      and r.end_date >= p_start_date
  ) then
    raise exception 'leave_overlap' using errcode = '23P01';
  end if;

  insert into public.leave_requests (id, driver_id, leave_type_id, start_date, end_date, reason, created_by)
  values (p_request_id, v_uid, p_leave_type_id, p_start_date, p_end_date, v_reason, v_uid)
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function public.request_leave(
  p_request_id uuid,
  p_leave_type_id uuid,
  p_start_date date,
  p_end_date date,
  p_reason text
)
returns public.leave_requests
language sql
security invoker
set search_path = ''
as $$
  select * from private.request_leave(p_request_id, p_leave_type_id, p_start_date, p_end_date, p_reason)
$$;

create or replace function private.cancel_leave_request(p_request_id uuid, p_reason text)
returns public.leave_requests
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_role text := private.current_app_role();
  v_today date := (now() at time zone private.app_timezone())::date;
  v_reason text := nullif(btrim(coalesce(p_reason, '')), '');
  v_row public.leave_requests;
begin
  if v_role is null then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_request_id is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if v_reason is not null and char_length(v_reason) > 500 then
    raise exception 'reason_too_long' using errcode = '22023';
  end if;

  select * into v_row from public.leave_requests where id = p_request_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_role = 'driver' and v_row.driver_id <> v_uid then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_row.status = 'cancelled' then
    return v_row;
  end if;
  if v_role = 'driver' and v_row.start_date <= v_today then
    raise exception 'leave_already_started' using errcode = '22023';
  end if;

  update public.leave_requests
  set status = 'cancelled',
      cancelled_at = now(),
      cancelled_by = v_uid,
      cancel_reason = v_reason
  where id = p_request_id
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function public.cancel_leave_request(p_request_id uuid, p_reason text)
returns public.leave_requests
language sql
security invoker
set search_path = ''
as $$
  select * from private.cancel_leave_request(p_request_id, p_reason)
$$;

create or replace function private.add_leave_type(
  p_code text,
  p_name_en text,
  p_name_id text,
  p_name_it text,
  p_sort_order integer
)
returns public.leave_types
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.leave_types;
  v_code text := lower(btrim(coalesce(p_code, '')));
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_code = '' or p_name_en is null or p_name_id is null or p_name_it is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if v_code !~ '^[a-z][a-z0-9_]{1,39}$' then
    raise exception 'invalid_code' using errcode = '22023';
  end if;
  if exists (select 1 from public.leave_types t where t.code = v_code) then
    raise exception 'duplicate_code' using errcode = '23505';
  end if;

  insert into public.leave_types (code, name_en, name_id, name_it, sort_order, created_by, updated_by)
  values (v_code, btrim(p_name_en), btrim(p_name_id), btrim(p_name_it), coalesce(p_sort_order, 0), auth.uid(), auth.uid())
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function public.add_leave_type(
  p_code text,
  p_name_en text,
  p_name_id text,
  p_name_it text,
  p_sort_order integer
)
returns public.leave_types
language sql
security invoker
set search_path = ''
as $$
  select * from private.add_leave_type(p_code, p_name_en, p_name_id, p_name_it, p_sort_order)
$$;

create or replace function private.update_leave_type(
  p_leave_type_id uuid,
  p_name_en text,
  p_name_id text,
  p_name_it text,
  p_sort_order integer,
  p_is_active boolean
)
returns public.leave_types
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.leave_types;
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_leave_type_id is null or p_name_en is null or p_name_id is null or p_name_it is null
    or p_sort_order is null or p_is_active is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  update public.leave_types
  set name_en = btrim(p_name_en),
      name_id = btrim(p_name_id),
      name_it = btrim(p_name_it),
      sort_order = p_sort_order,
      is_active = p_is_active,
      updated_at = now(),
      updated_by = auth.uid()
  where id = p_leave_type_id
  returning * into v_row;

  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  return v_row;
end;
$$;

create or replace function public.update_leave_type(
  p_leave_type_id uuid,
  p_name_en text,
  p_name_id text,
  p_name_it text,
  p_sort_order integer,
  p_is_active boolean
)
returns public.leave_types
language sql
security invoker
set search_path = ''
as $$
  select * from private.update_leave_type(p_leave_type_id, p_name_en, p_name_id, p_name_it, p_sort_order, p_is_active)
$$;

create or replace function private.on_leave_request_changed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event text;
  v_payload jsonb;
  v_notify_driver boolean := false;
begin
  if tg_op = 'INSERT' then
    v_event := 'leave_requested';
  elsif new.status = 'cancelled' and old.status = 'active' then
    v_event := 'leave_cancelled';
    v_notify_driver := new.cancelled_by is distinct from new.driver_id;
  else
    return null;
  end if;

  select jsonb_build_object(
    'leave_request_id', new.id,
    'driver_id', new.driver_id,
    'driver_name', d.full_name,
    'leave_type_code', t.code,
    'leave_type_name_en', t.name_en,
    'leave_type_name_id', t.name_id,
    'leave_type_name_it', t.name_it,
    'start_date', new.start_date,
    'end_date', new.end_date,
    'reason', new.reason,
    'cancelled_by_name', c.full_name,
    'cancelled_by_driver', new.cancelled_by is not distinct from new.driver_id,
    'cancel_reason', new.cancel_reason
  )
  into v_payload
  from public.profiles d
  join public.leave_types t on t.id = new.leave_type_id
  left join public.profiles c on c.id = new.cancelled_by
  where d.id = new.driver_id;

  insert into public.notification_outbox (event, channel, recipient_id, payload)
  select v_event, ch.channel, p.id, v_payload
  from public.profiles p
  cross join (values ('whatsapp'), ('push')) as ch (channel)
  where p.is_active
    and (ch.channel = 'push' or p.whatsapp_number is not null)
    and (
      (v_notify_driver and p.id = new.driver_id)
      or (not v_notify_driver and p.role = 'director')
    );

  return null;
end;
$$;

create trigger leave_requests_notify
  after insert or update of status on public.leave_requests
  for each row execute function private.on_leave_request_changed();

revoke all on function private.request_leave(uuid, uuid, date, date, text) from public, anon, authenticated;
revoke all on function private.cancel_leave_request(uuid, text) from public, anon, authenticated;
revoke all on function private.add_leave_type(text, text, text, text, integer) from public, anon, authenticated;
revoke all on function private.update_leave_type(uuid, text, text, text, integer, boolean) from public, anon, authenticated;
revoke all on function private.on_leave_request_changed() from public, anon, authenticated;

grant execute on function private.request_leave(uuid, uuid, date, date, text) to authenticated;
grant execute on function private.cancel_leave_request(uuid, text) to authenticated;
grant execute on function private.add_leave_type(text, text, text, text, integer) to authenticated;
grant execute on function private.update_leave_type(uuid, text, text, text, integer, boolean) to authenticated;

revoke all on function public.request_leave(uuid, uuid, date, date, text) from public, anon;
revoke all on function public.cancel_leave_request(uuid, text) from public, anon;
revoke all on function public.add_leave_type(text, text, text, text, integer) from public, anon;
revoke all on function public.update_leave_type(uuid, text, text, text, integer, boolean) from public, anon;

grant execute on function public.request_leave(uuid, uuid, date, date, text) to authenticated;
grant execute on function public.cancel_leave_request(uuid, text) to authenticated;
grant execute on function public.add_leave_type(text, text, text, text, integer) to authenticated;
grant execute on function public.update_leave_type(uuid, text, text, text, integer, boolean) to authenticated;
