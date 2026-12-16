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
    b.work_start,
    b.work_end,
    wk.seconds,
    wk.seconds - ot.seconds,
    ot.seconds
  from public.attendance_log a
  left join lateral private.policy_for(a.work_date) pol on true
  cross join lateral (
    select
      coalesce(pol.work_start, time '07:00') as work_start,
      coalesce(pol.work_end, time '17:00') as work_end,
      (a.work_date + coalesce(pol.work_start, time '07:00')) at time zone 'Asia/Jakarta' as start_at,
      (a.work_date + coalesce(pol.work_end, time '17:00')) at time zone 'Asia/Jakarta' as end_at
  ) b
  cross join lateral (
    select extract(isodow from a.work_date)::smallint = any (coalesce(pol.weekend_days, '{}'::smallint[])) as is_weekend
  ) w
  cross join lateral (
    select case
      when a.clock_out_at is null then null
      else greatest(extract(epoch from a.clock_out_at - greatest(a.clock_in_at, b.start_at)), 0)::bigint
    end as seconds
  ) wk
  cross join lateral (
    select case
      when wk.seconds is null then null
      when w.is_weekend and coalesce(pol.weekend_is_overtime, false) then wk.seconds
      else greatest(extract(epoch from a.clock_out_at - greatest(a.clock_in_at, b.end_at)), 0)::bigint
    end as seconds
  ) ot
  where a.work_date between p_from and p_to
  order by a.work_date, a.driver_name;
end;
$$;

revoke all on function private.attendance_summary(date, date) from public, anon, authenticated;
grant execute on function private.attendance_summary(date, date) to authenticated;
