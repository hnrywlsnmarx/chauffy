alter table public.notification_outbox
  drop constraint notification_outbox_event_check;

alter table public.notification_outbox
  add constraint notification_outbox_event_check
  check (event in ('pickup_started', 'pickup_requested', 'pickup_cancelled', 'driver_arrived', 'arrival_cancelled'));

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
  v_request public.pickup_requests;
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

  select * into v_request
  from public.pickup_requests r
  where r.arrival_id = p_arrival_id
    and r.status = 'arrived'
  for update;

  if v_request.id is not null then
    update public.pickup_requests
    set status = 'pending',
        arrived_at = null,
        arrival_id = null
    where id = v_request.id;
  end if;

  if v_role = 'driver' then
    insert into public.notification_outbox (event, channel, recipient_id, payload)
    select
      'arrival_cancelled',
      c.channel,
      p.id,
      jsonb_build_object(
        'arrival_id', v_arrival.id,
        'request_id', v_request.id,
        'driver_id', v_arrival.driver_id,
        'driver_name', d.full_name,
        'arrived_at', v_arrival.arrived_at,
        'cancelled_at', v_arrival.cancelled_at,
        'is_offline', v_arrival.is_offline
      )
    from public.profiles p
    cross join (select full_name from public.profiles where id = v_arrival.driver_id) d
    cross join (values ('whatsapp'), ('push')) as c (channel)
    where p.role = 'director'
      and p.is_active
      and (v_request.id is null or p.id = v_request.requested_by)
      and (
        (c.channel = 'whatsapp' and p.whatsapp_number is not null)
        or (c.channel = 'push' and exists (select 1 from public.push_tokens t where t.user_id = p.id))
      );
  end if;

  return v_arrival;
end;
$$;
