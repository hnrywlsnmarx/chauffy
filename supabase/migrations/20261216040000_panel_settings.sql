create or replace function private.add_work_policy(
  p_effective_from date,
  p_normal_daily_minutes integer,
  p_weekend_days smallint[],
  p_weekend_is_overtime boolean,
  p_max_open_hours integer,
  p_note text
)
returns public.work_policies
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.work_policies;
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_effective_from is null or p_max_open_hours is null or p_weekend_is_overtime is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if p_effective_from < (now() at time zone private.app_timezone())::date then
    raise exception 'effective_from_in_past' using errcode = '22023';
  end if;
  if char_length(coalesce(p_note, '')) > 200 then
    raise exception 'note_too_long' using errcode = '22023';
  end if;
  if exists (select 1 from public.work_policies wp where wp.effective_from = p_effective_from) then
    raise exception 'effective_from_taken' using errcode = '23505';
  end if;

  insert into public.work_policies (
    effective_from, normal_daily_minutes, weekend_days, weekend_is_overtime, max_open_hours, note, created_by
  )
  values (
    p_effective_from,
    p_normal_daily_minutes,
    coalesce(array(select distinct d from unnest(p_weekend_days) as d where d is not null order by d), '{}'),
    p_weekend_is_overtime,
    p_max_open_hours,
    nullif(btrim(p_note), ''),
    auth.uid()
  )
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function private.delete_work_policy(p_policy_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_effective_from date;
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  select wp.effective_from into v_effective_from
  from public.work_policies wp
  where wp.id = p_policy_id
  for update;

  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if v_effective_from <= (now() at time zone private.app_timezone())::date then
    raise exception 'policy_already_effective' using errcode = '22023';
  end if;

  delete from public.work_policies where id = p_policy_id;
end;
$$;

create or replace function private.update_staff_profile(
  p_user_id uuid,
  p_role text,
  p_is_active boolean,
  p_whatsapp_number text
)
returns public.profiles
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.profiles;
  v_whatsapp text := nullif(regexp_replace(coalesce(p_whatsapp_number, ''), '[\s+-]', '', 'g'), '');
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_user_id is null or p_role is null or p_is_active is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if p_role not in ('driver', 'director', 'admin') then
    raise exception 'invalid_role' using errcode = '22023';
  end if;
  if v_whatsapp is not null and v_whatsapp !~ '^[1-9][0-9]{7,14}$' then
    raise exception 'invalid_whatsapp_number' using errcode = '22023';
  end if;
  if p_user_id = auth.uid() and (p_role <> 'admin' or not p_is_active) then
    raise exception 'cannot_demote_self' using errcode = '42501';
  end if;

  perform 1
  from public.profiles p
  where p.role = 'admin' and p.is_active
  for update;

  update public.profiles
  set role = p_role,
      is_active = p_is_active,
      whatsapp_number = v_whatsapp
  where id = p_user_id
  returning * into v_row;

  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not exists (select 1 from public.profiles p where p.role = 'admin' and p.is_active) then
    raise exception 'last_admin' using errcode = '42501';
  end if;

  return v_row;
end;
$$;

create or replace function public.add_work_policy(
  p_effective_from date,
  p_normal_daily_minutes integer,
  p_weekend_days smallint[],
  p_weekend_is_overtime boolean,
  p_max_open_hours integer,
  p_note text
)
returns public.work_policies
language sql
security invoker
set search_path = ''
as $$
  select * from private.add_work_policy(
    p_effective_from, p_normal_daily_minutes, p_weekend_days, p_weekend_is_overtime, p_max_open_hours, p_note
  )
$$;

create or replace function public.delete_work_policy(p_policy_id uuid)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.delete_work_policy(p_policy_id)
$$;

create or replace function public.update_staff_profile(
  p_user_id uuid,
  p_role text,
  p_is_active boolean,
  p_whatsapp_number text
)
returns public.profiles
language sql
security invoker
set search_path = ''
as $$
  select * from private.update_staff_profile(p_user_id, p_role, p_is_active, p_whatsapp_number)
$$;

revoke all on function private.add_work_policy(date, integer, smallint[], boolean, integer, text) from public, anon, authenticated;
revoke all on function private.delete_work_policy(uuid) from public, anon, authenticated;
revoke all on function private.update_staff_profile(uuid, text, boolean, text) from public, anon, authenticated;

grant execute on function private.add_work_policy(date, integer, smallint[], boolean, integer, text) to authenticated;
grant execute on function private.delete_work_policy(uuid) to authenticated;
grant execute on function private.update_staff_profile(uuid, text, boolean, text) to authenticated;

revoke all on function public.add_work_policy(date, integer, smallint[], boolean, integer, text) from public, anon;
revoke all on function public.delete_work_policy(uuid) from public, anon;
revoke all on function public.update_staff_profile(uuid, text, boolean, text) from public, anon;

grant execute on function public.add_work_policy(date, integer, smallint[], boolean, integer, text) to authenticated;
grant execute on function public.delete_work_policy(uuid) to authenticated;
grant execute on function public.update_staff_profile(uuid, text, boolean, text) to authenticated;
