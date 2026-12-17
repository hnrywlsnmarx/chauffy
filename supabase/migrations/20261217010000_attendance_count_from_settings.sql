alter table public.work_policies
  add column count_from_weekday text not null default 'work_start',
  add column count_from_weekend text not null default 'clock_in',
  add column count_from_collective text not null default 'work_start',
  add column count_from_national text not null default 'clock_in',
  add constraint work_policies_count_from_check check (
    count_from_weekday in ('work_start', 'clock_in')
    and count_from_weekend in ('work_start', 'clock_in')
    and count_from_collective in ('work_start', 'clock_in')
    and count_from_national in ('work_start', 'clock_in')
  );

update public.work_policies
set count_from_weekend = case when weekend_is_overtime then 'clock_in' else 'work_start' end;

drop function if exists public.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time, integer);
drop function if exists private.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time, integer);

create function private.add_work_policy(
  p_effective_from date,
  p_normal_daily_minutes integer,
  p_weekend_days smallint[],
  p_weekend_is_overtime boolean,
  p_max_open_hours integer,
  p_note text,
  p_work_start time,
  p_work_end time,
  p_lunch_minutes integer,
  p_count_from_weekday text,
  p_count_from_weekend text,
  p_count_from_collective text,
  p_count_from_national text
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
    or p_work_start is null or p_work_end is null or p_lunch_minutes is null
    or p_count_from_weekday is null or p_count_from_weekend is null
    or p_count_from_collective is null or p_count_from_national is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;
  if p_effective_from < (now() at time zone private.app_timezone())::date then
    raise exception 'effective_from_in_past' using errcode = '22023';
  end if;
  if p_work_end <= p_work_start then
    raise exception 'work_end_before_start' using errcode = '22023';
  end if;
  if p_lunch_minutes < 0 or p_lunch_minutes > 240 then
    raise exception 'lunch_out_of_range' using errcode = '22023';
  end if;
  if not (
    p_count_from_weekday in ('work_start', 'clock_in')
    and p_count_from_weekend in ('work_start', 'clock_in')
    and p_count_from_collective in ('work_start', 'clock_in')
    and p_count_from_national in ('work_start', 'clock_in')
  ) then
    raise exception 'invalid_count_from' using errcode = '22023';
  end if;
  if char_length(coalesce(p_note, '')) > 200 then
    raise exception 'note_too_long' using errcode = '22023';
  end if;
  if exists (select 1 from public.work_policies wp where wp.effective_from = p_effective_from) then
    raise exception 'effective_from_taken' using errcode = '23505';
  end if;

  insert into public.work_policies (
    effective_from, normal_daily_minutes, weekend_days, weekend_is_overtime, max_open_hours, note,
    work_start, work_end, lunch_minutes,
    count_from_weekday, count_from_weekend, count_from_collective, count_from_national,
    created_by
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
    p_lunch_minutes,
    p_count_from_weekday,
    p_count_from_weekend,
    p_count_from_collective,
    p_count_from_national,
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
  p_work_end time,
  p_lunch_minutes integer,
  p_count_from_weekday text,
  p_count_from_weekend text,
  p_count_from_collective text,
  p_count_from_national text
)
returns public.work_policies
language sql
security invoker
set search_path = ''
as $$
  select * from private.add_work_policy(
    p_effective_from, p_normal_daily_minutes, p_weekend_days, p_weekend_is_overtime, p_max_open_hours, p_note,
    p_work_start, p_work_end, p_lunch_minutes,
    p_count_from_weekday, p_count_from_weekend, p_count_from_collective, p_count_from_national
  )
$$;

create or replace function private.attendance_summary(p_from date, p_to date)
returns table (
  attendance_id uuid,
  driver_id uuid,
  driver_name text,
  work_date date,
  is_weekend boolean,
  holiday_name text,
  holiday_kind text,
  is_full_overtime boolean,
  clock_in_at timestamptz,
  clock_out_at timestamptz,
  count_start_at timestamptz,
  state text,
  is_offline boolean,
  work_start time,
  work_end time,
  attendance_seconds bigint,
  lunch_seconds bigint,
  worked_seconds bigint,
  standard_seconds bigint,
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
    d.is_weekend,
    h.name,
    h.kind,
    d.full_overtime,
    a.clock_in_at,
    a.clock_out_at,
    c.count_start_at,
    a.state,
    a.clock_in_is_offline or coalesce(a.clock_out_is_offline, false),
    b.work_start,
    b.work_end,
    att.seconds,
    b.lunch_seconds,
    wk.seconds,
    c.standard_seconds,
    wk.seconds - ot.seconds,
    ot.seconds
  from public.attendance_log a
  left join lateral private.policy_for(a.work_date) pol on true
  left join public.public_holidays h on h.holiday_date = a.work_date
  cross join lateral (
    select
      coalesce(pol.work_start, time '07:00') as work_start,
      coalesce(pol.work_end, time '17:00') as work_end,
      coalesce(pol.lunch_minutes, 60)::bigint * 60 as lunch_seconds,
      coalesce(pol.normal_daily_minutes, 480)::bigint * 60 as standard_seconds
  ) b
  cross join lateral (
    select
      w.is_weekend,
      coalesce(h.kind = 'national', false) or (w.is_weekend and coalesce(pol.weekend_is_overtime, false)) as full_overtime,
      case
        when h.kind = 'national' then coalesce(pol.count_from_national, 'clock_in')
        when h.kind = 'collective' then coalesce(pol.count_from_collective, 'work_start')
        when w.is_weekend then coalesce(pol.count_from_weekend, 'work_start')
        else coalesce(pol.count_from_weekday, 'work_start')
      end as count_from
    from (
      select extract(isodow from a.work_date)::smallint = any (coalesce(pol.weekend_days, '{}'::smallint[])) as is_weekend
    ) w
  ) d
  cross join lateral (
    select
      case
        when d.count_from = 'clock_in' then a.clock_in_at
        else greatest(a.clock_in_at, (a.work_date + b.work_start) at time zone 'Asia/Jakarta')
      end as count_start_at,
      case when d.full_overtime then 0::bigint else b.standard_seconds end as standard_seconds
  ) c
  cross join lateral (
    select case
      when a.clock_out_at is null then null
      else greatest(extract(epoch from a.clock_out_at - c.count_start_at), 0)::bigint
    end as seconds
  ) att
  cross join lateral (
    select att.seconds - least(att.seconds, b.lunch_seconds) as seconds
  ) wk
  cross join lateral (
    select case
      when wk.seconds is null then null
      when d.full_overtime then wk.seconds
      else greatest(wk.seconds - c.standard_seconds, 0)
    end as seconds
  ) ot
  where a.work_date between p_from and p_to
  order by a.work_date, a.driver_name;
end;
$$;

revoke all on function private.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text) from public, anon, authenticated;
revoke all on function private.attendance_summary(date, date) from public, anon, authenticated;

grant execute on function private.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text) to authenticated;
grant execute on function private.attendance_summary(date, date) to authenticated;

revoke all on function public.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text) from public, anon;

grant execute on function public.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text) to authenticated;
