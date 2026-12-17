alter table public.leave_types
  add column if not exists earliest_start_offset_days integer not null default 0;

alter table public.leave_types drop constraint if exists leave_types_offset_check;
alter table public.leave_types
  add constraint leave_types_offset_check check (earliest_start_offset_days between -30 and 30);

update public.leave_types set earliest_start_offset_days = 1, updated_at = now() where code = 'annual';
update public.leave_types set earliest_start_offset_days = -7, updated_at = now() where code = 'sick';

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
  v_type public.leave_types;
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
  select * into v_type from public.leave_types t where t.id = p_leave_type_id and t.is_active;
  if not found then
    raise exception 'invalid_leave_type' using errcode = '22023';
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

  insert into public.leave_requests (id, driver_id, leave_type_id, start_date, end_date, reason, created_by)
  values (p_request_id, v_uid, p_leave_type_id, p_start_date, p_end_date, v_reason, v_uid)
  returning * into v_row;

  return v_row;
end;
$$;

drop function if exists public.add_leave_type(text, text, text, text, integer);
drop function if exists private.add_leave_type(text, text, text, text, integer);
drop function if exists public.update_leave_type(uuid, text, text, text, integer, boolean);
drop function if exists private.update_leave_type(uuid, text, text, text, integer, boolean);

create or replace function private.add_leave_type(
  p_code text,
  p_name_en text,
  p_name_id text,
  p_name_it text,
  p_earliest_start_offset_days integer,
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
  if v_code = '' or p_name_en is null or p_name_id is null or p_name_it is null
    or p_earliest_start_offset_days is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if p_earliest_start_offset_days not between -30 and 30 then
    raise exception 'offset_out_of_range' using errcode = '22023';
  end if;
  if v_code !~ '^[a-z][a-z0-9_]{1,39}$' then
    raise exception 'invalid_code' using errcode = '22023';
  end if;
  if exists (select 1 from public.leave_types t where t.code = v_code) then
    raise exception 'duplicate_code' using errcode = '23505';
  end if;

  insert into public.leave_types (
    code, name_en, name_id, name_it, earliest_start_offset_days, sort_order, created_by, updated_by
  )
  values (
    v_code, btrim(p_name_en), btrim(p_name_id), btrim(p_name_it), p_earliest_start_offset_days,
    coalesce(p_sort_order, 0), auth.uid(), auth.uid()
  )
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function public.add_leave_type(
  p_code text,
  p_name_en text,
  p_name_id text,
  p_name_it text,
  p_earliest_start_offset_days integer,
  p_sort_order integer
)
returns public.leave_types
language sql
security invoker
set search_path = ''
as $$
  select * from private.add_leave_type(p_code, p_name_en, p_name_id, p_name_it, p_earliest_start_offset_days, p_sort_order)
$$;

create or replace function private.update_leave_type(
  p_leave_type_id uuid,
  p_name_en text,
  p_name_id text,
  p_name_it text,
  p_earliest_start_offset_days integer,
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
    or p_earliest_start_offset_days is null or p_sort_order is null or p_is_active is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if p_earliest_start_offset_days not between -30 and 30 then
    raise exception 'offset_out_of_range' using errcode = '22023';
  end if;

  update public.leave_types
  set name_en = btrim(p_name_en),
      name_id = btrim(p_name_id),
      name_it = btrim(p_name_it),
      earliest_start_offset_days = p_earliest_start_offset_days,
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
  p_earliest_start_offset_days integer,
  p_sort_order integer,
  p_is_active boolean
)
returns public.leave_types
language sql
security invoker
set search_path = ''
as $$
  select * from private.update_leave_type(
    p_leave_type_id, p_name_en, p_name_id, p_name_it, p_earliest_start_offset_days, p_sort_order, p_is_active
  )
$$;

revoke all on function private.request_leave(uuid, uuid, date, date, text) from public, anon, authenticated;
revoke all on function private.add_leave_type(text, text, text, text, integer, integer) from public, anon, authenticated;
revoke all on function private.update_leave_type(uuid, text, text, text, integer, integer, boolean) from public, anon, authenticated;

grant execute on function private.request_leave(uuid, uuid, date, date, text) to authenticated;
grant execute on function private.add_leave_type(text, text, text, text, integer, integer) to authenticated;
grant execute on function private.update_leave_type(uuid, text, text, text, integer, integer, boolean) to authenticated;

revoke all on function public.add_leave_type(text, text, text, text, integer, integer) from public, anon;
revoke all on function public.update_leave_type(uuid, text, text, text, integer, integer, boolean) from public, anon;

grant execute on function public.add_leave_type(text, text, text, text, integer, integer) to authenticated;
grant execute on function public.update_leave_type(uuid, text, text, text, integer, integer, boolean) to authenticated;

notify pgrst, 'reload schema';
