alter table public.menu_settings drop constraint menu_settings_key_check;
alter table public.menu_settings
  add constraint menu_settings_key_check
  check (menu_key in ('dashboard', 'attendance', 'attendance_summary', 'shifts', 'rekap'));

insert into public.menu_settings (menu_key)
values ('attendance_summary')
on conflict (menu_key) do nothing;

alter table public.work_policies
  add column work_start time not null default '07:00',
  add column work_end time not null default '17:00',
  add constraint work_policies_hours_check check (work_end > work_start);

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

drop function if exists public.add_work_policy(date, integer, smallint[], boolean, integer, text);
drop function if exists private.add_work_policy(date, integer, smallint[], boolean, integer, text);

create function private.add_work_policy(
  p_effective_from date,
  p_normal_daily_minutes integer,
  p_weekend_days smallint[],
  p_weekend_is_overtime boolean,
  p_max_open_hours integer,
  p_note text,
  p_work_start time,
  p_work_end time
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
  if p_effective_from is null or p_max_open_hours is null or p_weekend_is_overtime is null
    or p_work_start is null or p_work_end is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if p_effective_from < (now() at time zone private.app_timezone())::date then
    raise exception 'effective_from_in_past' using errcode = '22023';
  end if;
  if p_work_end <= p_work_start then
    raise exception 'work_end_before_start' using errcode = '22023';
  end if;
  if char_length(coalesce(p_note, '')) > 200 then
    raise exception 'note_too_long' using errcode = '22023';
  end if;
  if exists (select 1 from public.work_policies wp where wp.effective_from = p_effective_from) then
    raise exception 'effective_from_taken' using errcode = '23505';
  end if;

  insert into public.work_policies (
    effective_from, normal_daily_minutes, weekend_days, weekend_is_overtime, max_open_hours, note,
    work_start, work_end, created_by
  )
  values (
    p_effective_from,
    p_normal_daily_minutes,
    coalesce(array(select distinct d from unnest(p_weekend_days) as d where d is not null order by d), '{}'),
    p_weekend_is_overtime,
    p_max_open_hours,
    nullif(btrim(p_note), ''),
    p_work_start,
    p_work_end,
    auth.uid()
  )
  returning * into v_row;

  return v_row;
end;
$$;

create function public.add_work_policy(
  p_effective_from date,
  p_normal_daily_minutes integer,
  p_weekend_days smallint[],
  p_weekend_is_overtime boolean,
  p_max_open_hours integer,
  p_note text,
  p_work_start time,
  p_work_end time
)
returns public.work_policies
language sql
security invoker
set search_path = ''
as $$
  select * from private.add_work_policy(
    p_effective_from, p_normal_daily_minutes, p_weekend_days, p_weekend_is_overtime, p_max_open_hours, p_note,
    p_work_start, p_work_end
  )
$$;

create or replace function private.attendance_summary(p_from date, p_to date)
returns table (
  attendance_id uuid,
  driver_id uuid,
  driver_name text,
  work_date date,
  is_weekend boolean,
  clock_in_at timestamptz,
  clock_out_at timestamptz,
  state text,
  is_offline boolean,
  work_start time,
  work_end time,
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
  select
    a.id,
    a.driver_id,
    a.driver_name,
    a.work_date,
    w.is_weekend,
    a.clock_in_at,
    a.clock_out_at,
    a.state,
    a.clock_in_is_offline or coalesce(a.clock_out_is_offline, false),
    coalesce(pol.work_start, time '07:00'),
    coalesce(pol.work_end, time '17:00'),
    a.duration_seconds,
    a.duration_seconds - ot.seconds,
    ot.seconds
  from public.attendance_log a
  left join lateral private.policy_for(a.work_date) pol on true
  cross join lateral (
    select extract(isodow from a.work_date)::smallint = any (coalesce(pol.weekend_days, '{}'::smallint[])) as is_weekend
  ) w
  cross join lateral (
    select case
      when a.clock_out_at is null then null
      when w.is_weekend and coalesce(pol.weekend_is_overtime, false) then a.duration_seconds
      else greatest(
        extract(epoch from a.clock_out_at - greatest(
          (a.work_date + coalesce(pol.work_end, time '17:00')) at time zone 'Asia/Jakarta',
          a.clock_in_at
        )),
        0
      )::bigint
    end as seconds
  ) ot
  where a.work_date between p_from and p_to
  order by a.work_date, a.driver_name;
end;
$$;

create or replace function public.attendance_summary(p_from date, p_to date)
returns table (
  attendance_id uuid,
  driver_id uuid,
  driver_name text,
  work_date date,
  is_weekend boolean,
  clock_in_at timestamptz,
  clock_out_at timestamptz,
  state text,
  is_offline boolean,
  work_start time,
  work_end time,
  worked_seconds bigint,
  normal_seconds bigint,
  overtime_seconds bigint
)
language sql
stable
security invoker
set search_path = ''
as $$
  select * from private.attendance_summary(p_from, p_to)
$$;

revoke all on function private.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time) from public, anon, authenticated;
revoke all on function private.attendance_summary(date, date) from public, anon, authenticated;
revoke all on function private.policy_for(date) from public, anon, authenticated;

grant execute on function private.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time) to authenticated;
grant execute on function private.attendance_summary(date, date) to authenticated;
grant execute on function private.policy_for(date) to authenticated;

revoke all on function public.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time) from public, anon;
revoke all on function public.attendance_summary(date, date) from public, anon;

grant execute on function public.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time) to authenticated;
grant execute on function public.attendance_summary(date, date) to authenticated;
