create or replace function private.leave_working_days(p_start date, p_end date)
returns integer
language sql
stable
security definer
set search_path = ''
as $$
  select count(*)::integer
  from generate_series(p_start, p_end, interval '1 day') as g(day_ts)
  cross join lateral (select g.day_ts::date as day) d
  left join public.public_holidays h on h.holiday_date = d.day
  where case h.kind
    when 'national' then false
    when 'collective' then true
    else not (
      extract(isodow from d.day)::smallint
        = any (coalesce((private.policy_for(d.day)).weekend_days, '{6,7}'::smallint[]))
    )
  end
$$;

revoke all on function private.leave_working_days(date, date) from public, anon, authenticated;
grant execute on function private.leave_working_days(date, date) to authenticated;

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
  private.leave_working_days(r.start_date, r.end_date) as day_count,
  r.reason,
  r.status,
  r.created_at,
  r.cancelled_at,
  r.cancelled_by,
  c.full_name as cancelled_by_name,
  r.cancel_reason,
  r.status = 'active'
    and r.start_date > (now() at time zone 'Asia/Jakarta')::date as driver_can_cancel,
  r.attachment_path,
  r.attachment_name,
  r.attachment_mime,
  r.attachment_size
from public.leave_requests r
join public.profiles d on d.id = r.driver_id
join public.leave_types t on t.id = r.leave_type_id
left join public.profiles c on c.id = r.cancelled_by;

revoke all on table public.leave_log from public, anon, authenticated;
grant select on table public.leave_log to authenticated;

create or replace function private.request_leave(
  p_request_id uuid,
  p_leave_type_id uuid,
  p_start_date date,
  p_end_date date,
  p_reason text,
  p_attachment_path text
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
  v_type public.leave_types;
  v_row public.leave_requests;
  v_path text := nullif(btrim(coalesce(p_attachment_path, '')), '');
  v_object storage.objects;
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

  if p_end_date < p_start_date then
    raise exception 'leave_end_before_start' using errcode = '22023';
  end if;
  if p_end_date - p_start_date > 59 then
    raise exception 'leave_too_long' using errcode = '22023';
  end if;
  if private.leave_working_days(p_start_date, p_end_date) = 0 then
    raise exception 'leave_no_working_days' using errcode = '22023';
  end if;
  select * into v_type from public.leave_types t where t.id = p_leave_type_id and t.is_active;
  if not found then
    raise exception 'invalid_leave_type' using errcode = '22023';
  end if;
  if v_reason is null and v_type.reason_required then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  if char_length(coalesce(v_reason, '')) > 500 then
    raise exception 'reason_too_long' using errcode = '22023';
  end if;
  if v_path is null and v_type.attachment_required then
    raise exception 'attachment_required' using errcode = '22023';
  end if;
  if v_path is not null then
    if left(v_path, char_length(v_uid::text || '/' || p_request_id::text || '/'))
      <> v_uid::text || '/' || p_request_id::text || '/' then
      raise exception 'invalid_attachment' using errcode = '22023';
    end if;
    select * into v_object
    from storage.objects o
    where o.bucket_id = 'leave-attachments' and o.name = v_path;
    if not found then
      raise exception 'attachment_missing' using errcode = '22023';
    end if;
  end if;
  if p_start_date < v_today + v_type.earliest_start_offset_days then
    raise exception 'leave_start_too_early' using errcode = '22023',
      detail = (v_today + v_type.earliest_start_offset_days)::text;
  end if;
  if p_start_date > v_today + 365 then
    raise exception 'leave_too_far_ahead' using errcode = '22023';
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

  insert into public.leave_requests (
    id, driver_id, leave_type_id, start_date, end_date, reason, created_by,
    attachment_path, attachment_name, attachment_mime, attachment_size
  )
  values (
    p_request_id, v_uid, p_leave_type_id, p_start_date, p_end_date, v_reason, v_uid,
    v_path,
    case when v_path is not null then regexp_replace(v_path, '^.*/', '') end,
    v_object.metadata ->> 'mimetype',
    (v_object.metadata ->> 'size')::bigint
  )
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function public.request_leave(
  p_request_id uuid,
  p_leave_type_id uuid,
  p_start_date date,
  p_end_date date,
  p_reason text,
  p_attachment_path text
)
returns public.leave_requests
language sql
security invoker
set search_path = ''
as $$
  select * from private.request_leave(
    p_request_id, p_leave_type_id, p_start_date, p_end_date, p_reason, p_attachment_path
  )
$$;

revoke all on function private.request_leave(uuid, uuid, date, date, text, text) from public, anon, authenticated;
grant execute on function private.request_leave(uuid, uuid, date, date, text, text) to authenticated;
revoke all on function public.request_leave(uuid, uuid, date, date, text, text) from public, anon;
grant execute on function public.request_leave(uuid, uuid, date, date, text, text) to authenticated;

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
    'cancel_reason', new.cancel_reason,
    'day_count', private.leave_working_days(new.start_date, new.end_date),
    'has_attachment', new.attachment_path is not null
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

revoke all on function private.on_leave_request_changed() from public, anon, authenticated;

notify pgrst, 'reload schema';
