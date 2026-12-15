create extension if not exists pg_net with schema extensions;

grant usage on schema private to service_role;

alter table public.profiles
  add column whatsapp_number text,
  add column language text not null default 'en',
  add constraint profiles_whatsapp_number_check check (whatsapp_number is null or whatsapp_number ~ '^[1-9][0-9]{7,14}$'),
  add constraint profiles_language_check check (language ~ '^[a-z]{2}$');

create table public.pickup_requests (
  id uuid primary key,
  requested_by uuid not null references public.profiles (id),
  note text,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  cancelled_at timestamptz,
  fulfilled_at timestamptz,
  fulfilled_shift_id uuid references public.shifts (id),
  constraint pickup_requests_status_check check (status in ('pending', 'cancelled', 'fulfilled')),
  constraint pickup_requests_note_check check (note is null or char_length(note) between 1 and 500),
  constraint pickup_requests_state_check check (
    (status = 'pending' and cancelled_at is null and fulfilled_at is null and fulfilled_shift_id is null)
    or (status = 'cancelled' and cancelled_at is not null and fulfilled_at is null and fulfilled_shift_id is null)
    or (status = 'fulfilled' and fulfilled_at is not null and cancelled_at is null and fulfilled_shift_id is not null)
  )
);

create unique index pickup_requests_one_pending_per_requester
  on public.pickup_requests (requested_by)
  where status = 'pending';
create index pickup_requests_created_idx on public.pickup_requests (created_at desc);
create index pickup_requests_pending_idx on public.pickup_requests (created_at) where status = 'pending';

create table public.push_tokens (
  token text primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  platform text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint push_tokens_platform_check check (platform in ('android', 'ios')),
  constraint push_tokens_token_check check (char_length(token) between 1 and 4096)
);

create index push_tokens_user_idx on public.push_tokens (user_id);

create table public.notification_outbox (
  id bigint generated always as identity primary key,
  event text not null,
  channel text not null,
  recipient_id uuid not null references public.profiles (id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  status text not null default 'pending',
  attempts integer not null default 0,
  last_error text,
  created_at timestamptz not null default now(),
  claimed_at timestamptz,
  processed_at timestamptz,
  constraint notification_outbox_event_check check (event in ('pickup_started', 'pickup_requested', 'pickup_cancelled')),
  constraint notification_outbox_channel_check check (channel in ('whatsapp', 'push')),
  constraint notification_outbox_status_check check (status in ('pending', 'processing', 'sent', 'failed', 'skipped')),
  constraint notification_outbox_attempts_check check (attempts >= 0)
);

create index notification_outbox_open_idx
  on public.notification_outbox (id)
  where status in ('pending', 'processing');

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
  v_pending_id uuid;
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

  select r.id into v_pending_id
  from public.pickup_requests r
  where r.requested_by = v_uid
    and r.status = 'pending';

  if found then
    raise exception 'pickup_already_requested' using errcode = 'P0001', detail = v_pending_id::text;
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
  if v_request.status <> 'pending' then
    raise exception 'request_not_pending' using errcode = 'P0001';
  end if;

  update public.pickup_requests
  set status = 'cancelled', cancelled_at = now()
  where id = p_request_id
  returning * into v_request;

  return v_request;
end;
$$;

create or replace function private.register_push_token(p_token text, p_platform text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null or private.current_app_role() is null then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_token is null or btrim(p_token) = '' or p_platform is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  insert into public.push_tokens (token, user_id, platform)
  values (p_token, v_uid, p_platform)
  on conflict (token) do update
  set user_id = excluded.user_id,
      platform = excluded.platform,
      updated_at = now();
end;
$$;

create or replace function private.unregister_push_token(p_token text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  delete from public.push_tokens
  where token = p_token
    and user_id = auth.uid();
end;
$$;

create or replace function private.set_my_language(p_language text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_language is null or p_language !~ '^[a-z]{2}$' then
    raise exception 'invalid_language' using errcode = '22023';
  end if;
  update public.profiles
  set language = p_language
  where id = auth.uid()
    and language is distinct from p_language;
end;
$$;

create or replace function private.on_shift_started()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.pickup_requests
  set status = 'fulfilled',
      fulfilled_at = now(),
      fulfilled_shift_id = new.id
  where status = 'pending'
    and created_at <= new.start_at;

  insert into public.notification_outbox (event, channel, recipient_id, payload)
  select
    'pickup_started',
    'whatsapp',
    p.id,
    jsonb_build_object(
      'shift_id', new.id,
      'driver_id', new.driver_id,
      'driver_name', d.full_name,
      'start_at', new.start_at,
      'is_offline', new.start_is_offline,
      'lat', new.start_lat,
      'lng', new.start_lng
    )
  from public.profiles p
  cross join (select full_name from public.profiles where id = new.driver_id) d
  where p.role = 'director'
    and p.is_active
    and p.whatsapp_number is not null;

  return null;
end;
$$;

create trigger shifts_after_start
  after insert on public.shifts
  for each row execute function private.on_shift_started();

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
  elsif new.status = 'cancelled' and old.status = 'pending' then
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

create trigger pickup_requests_notify
  after insert or update of status on public.pickup_requests
  for each row execute function private.on_pickup_request_changed();

create or replace function private.dispatch_notifications()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_ids bigint[];
  v_url text;
  v_secret text;
begin
  select array_agg(i.id order by i.id) into v_ids from inserted i;
  if v_ids is null then
    return null;
  end if;

  begin
    select decrypted_secret into v_url from vault.decrypted_secrets where name = 'project_url';
    select decrypted_secret into v_secret from vault.decrypted_secrets where name = 'notify_secret';
    if v_url is null or v_secret is null then
      return null;
    end if;
    perform net.http_post(
      url := rtrim(v_url, '/') || '/functions/v1/notify',
      body := jsonb_build_object('ids', to_jsonb(v_ids)),
      headers := jsonb_build_object(
        'Content-Type', 'application/json',
        'x-notify-secret', v_secret
      ),
      timeout_milliseconds := 5000
    );
  exception when others then
    raise warning 'dispatch_notifications failed: %', sqlerrm;
  end;

  return null;
end;
$$;

create trigger notification_outbox_dispatch
  after insert on public.notification_outbox
  referencing new table as inserted
  for each statement execute function private.dispatch_notifications();

create or replace function private.claim_notifications(p_ids bigint[], p_limit integer)
returns table (
  id bigint,
  event text,
  channel text,
  payload jsonb,
  attempts integer,
  recipient_name text,
  recipient_language text,
  whatsapp_number text,
  push_tokens text[]
)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  return query
  with picked as (
    select o.id
    from public.notification_outbox o
    where (p_ids is null or o.id = any (p_ids))
      and o.attempts < 5
      and (
        o.status = 'pending'
        or (o.status = 'processing' and o.claimed_at < now() - interval '5 minutes')
      )
    order by o.id
    limit least(greatest(coalesce(p_limit, 20), 1), 100)
    for update skip locked
  ),
  claimed as (
    update public.notification_outbox o
    set status = 'processing',
        attempts = o.attempts + 1,
        claimed_at = now()
    from picked
    where o.id = picked.id
    returning o.*
  )
  select
    c.id,
    c.event,
    c.channel,
    c.payload,
    c.attempts,
    p.full_name,
    p.language,
    p.whatsapp_number,
    coalesce(
      (select array_agg(t.token order by t.updated_at desc) from public.push_tokens t where t.user_id = c.recipient_id),
      '{}'::text[]
    )
  from claimed c
  join public.profiles p on p.id = c.recipient_id
  order by c.id;
end;
$$;

create or replace function private.complete_notification(
  p_id bigint,
  p_result text,
  p_error text,
  p_invalid_tokens text[]
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_result is null or p_result not in ('sent', 'skipped', 'failed', 'retry') then
    raise exception 'invalid_result' using errcode = '22023';
  end if;

  update public.notification_outbox o
  set status = case
        when p_result = 'retry' and o.attempts < 5 then 'pending'
        when p_result = 'retry' then 'failed'
        else p_result
      end,
      last_error = left(p_error, 1000),
      processed_at = case when p_result = 'retry' and o.attempts < 5 then null else now() end
  where o.id = p_id
    and o.status = 'processing';

  if p_invalid_tokens is not null then
    delete from public.push_tokens where token = any (p_invalid_tokens);
  end if;
end;
$$;

create or replace function public.request_pickup(p_request_id uuid, p_note text default null)
returns public.pickup_requests
language sql
security invoker
set search_path = ''
as $$
  select * from private.request_pickup(p_request_id, p_note)
$$;

create or replace function public.cancel_pickup_request(p_request_id uuid)
returns public.pickup_requests
language sql
security invoker
set search_path = ''
as $$
  select * from private.cancel_pickup_request(p_request_id)
$$;

create or replace function public.register_push_token(p_token text, p_platform text)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.register_push_token(p_token, p_platform)
$$;

create or replace function public.unregister_push_token(p_token text)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.unregister_push_token(p_token)
$$;

create or replace function public.set_my_language(p_language text)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.set_my_language(p_language)
$$;

create or replace function public.claim_notifications(p_ids bigint[] default null, p_limit integer default 20)
returns table (
  id bigint,
  event text,
  channel text,
  payload jsonb,
  attempts integer,
  recipient_name text,
  recipient_language text,
  whatsapp_number text,
  push_tokens text[]
)
language sql
security invoker
set search_path = ''
as $$
  select * from private.claim_notifications(p_ids, p_limit)
$$;

create or replace function public.complete_notification(
  p_id bigint,
  p_result text,
  p_error text default null,
  p_invalid_tokens text[] default null
)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.complete_notification(p_id, p_result, p_error, p_invalid_tokens)
$$;

alter table public.pickup_requests enable row level security;
alter table public.push_tokens enable row level security;
alter table public.notification_outbox enable row level security;

create policy pickup_requests_select on public.pickup_requests
  for select to authenticated
  using (
    requested_by = (select auth.uid())
    or (select private.current_app_role()) in ('driver', 'admin')
  );

create policy push_tokens_select on public.push_tokens
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy notification_outbox_select on public.notification_outbox
  for select to authenticated
  using ((select private.current_app_role()) = 'admin');

revoke all on table
  public.pickup_requests,
  public.push_tokens,
  public.notification_outbox
from public, anon, authenticated;

grant select on table
  public.pickup_requests,
  public.push_tokens,
  public.notification_outbox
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
grant execute on function private.request_pickup(uuid, text) to authenticated;
grant execute on function private.cancel_pickup_request(uuid) to authenticated;
grant execute on function private.register_push_token(text, text) to authenticated;
grant execute on function private.unregister_push_token(text) to authenticated;
grant execute on function private.set_my_language(text) to authenticated;
grant execute on function private.claim_notifications(bigint[], integer) to service_role;
grant execute on function private.complete_notification(bigint, text, text, text[]) to service_role;

revoke all on function public.request_pickup(uuid, text) from public, anon;
revoke all on function public.cancel_pickup_request(uuid) from public, anon;
revoke all on function public.register_push_token(text, text) from public, anon;
revoke all on function public.unregister_push_token(text) from public, anon;
revoke all on function public.set_my_language(text) from public, anon;
revoke all on function public.claim_notifications(bigint[], integer) from public, anon, authenticated;
revoke all on function public.complete_notification(bigint, text, text, text[]) from public, anon, authenticated;

grant execute on function public.request_pickup(uuid, text) to authenticated;
grant execute on function public.cancel_pickup_request(uuid) to authenticated;
grant execute on function public.register_push_token(text, text) to authenticated;
grant execute on function public.unregister_push_token(text) to authenticated;
grant execute on function public.set_my_language(text) to authenticated;
grant execute on function public.claim_notifications(bigint[], integer) to service_role;
grant execute on function public.complete_notification(bigint, text, text, text[]) to service_role;

alter publication supabase_realtime add table public.pickup_requests;
