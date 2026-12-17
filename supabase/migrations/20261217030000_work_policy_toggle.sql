create table public.work_policy_activations (
  id uuid primary key default gen_random_uuid(),
  policy_id uuid not null references public.work_policies (id) on delete restrict,
  active_from date not null,
  activated_at timestamptz not null default now(),
  activated_by uuid references public.profiles (id) on delete set null default auth.uid()
);

create index work_policy_activations_order_idx
  on public.work_policy_activations (active_from desc, activated_at desc);

alter table public.work_policy_activations enable row level security;

create policy work_policy_activations_select on public.work_policy_activations
  for select to authenticated
  using ((select private.current_app_role()) is not null);

revoke all on table public.work_policy_activations from public, anon, authenticated;
grant select on table public.work_policy_activations to authenticated;

insert into public.work_policy_activations (policy_id, active_from, activated_at, activated_by)
select wp.id, wp.effective_from, wp.created_at, wp.created_by
from public.work_policies wp
where wp.effective_from <= (now() at time zone private.app_timezone())::date;

alter table public.work_policies drop constraint if exists work_policies_effective_from_key;
alter table public.work_policies alter column effective_from drop not null;

update public.work_policies wp
set effective_from = null
where not exists (select 1 from public.work_policy_activations a where a.policy_id = wp.id);

create or replace function private.policy_for(p_date date)
returns public.work_policies
language sql
stable
security definer
set search_path = ''
as $$
  select wp.*
  from public.work_policy_activations a
  join public.work_policies wp on wp.id = a.policy_id
  where a.active_from <= p_date
  order by a.active_from desc, a.activated_at desc
  limit 1
$$;

create function private.activate_work_policy(p_policy_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_today date := (now() at time zone private.app_timezone())::date;
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_policy_id is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  perform pg_advisory_xact_lock(hashtext('work_policy_activations'));

  if not exists (select 1 from public.work_policies wp where wp.id = p_policy_id) then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if (private.policy_for(v_today)).id is not distinct from p_policy_id then
    return;
  end if;

  insert into public.work_policy_activations (policy_id, active_from)
  values (p_policy_id, v_today);
end;
$$;

create function public.activate_work_policy(p_policy_id uuid)
returns void
language sql
security invoker
set search_path = ''
as $$
  select private.activate_work_policy(p_policy_id)
$$;

create or replace function private.delete_work_policy(p_policy_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  perform pg_advisory_xact_lock(hashtext('work_policy_activations'));

  perform 1 from public.work_policies wp where wp.id = p_policy_id for update;
  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if exists (select 1 from public.work_policy_activations a where a.policy_id = p_policy_id) then
    raise exception 'policy_already_effective' using errcode = '22023';
  end if;

  delete from public.work_policies where id = p_policy_id;
end;
$$;

drop function if exists public.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text, boolean);
drop function if exists private.add_work_policy(date, integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text, boolean);

create function private.add_work_policy(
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
  p_count_from_national text,
  p_overtime_deducts_lunch boolean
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
  if p_max_open_hours is null or p_weekend_is_overtime is null
    or p_work_start is null or p_work_end is null or p_lunch_minutes is null
    or p_count_from_weekday is null or p_count_from_weekend is null
    or p_count_from_collective is null or p_count_from_national is null or p_overtime_deducts_lunch is null then
    raise exception 'missing_argument' using errcode = '22004';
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

  insert into public.work_policies (
    normal_daily_minutes, weekend_days, weekend_is_overtime, max_open_hours, note,
    work_start, work_end, lunch_minutes,
    count_from_weekday, count_from_weekend, count_from_collective, count_from_national,
    overtime_deducts_lunch, created_by
  )
  values (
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
    p_overtime_deducts_lunch,
    auth.uid()
  )
  returning * into v_row;

  return v_row;
end;
$$;

create function public.add_work_policy(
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
  p_count_from_national text,
  p_overtime_deducts_lunch boolean
)
returns public.work_policies
language sql
security invoker
set search_path = ''
as $$
  select * from private.add_work_policy(
    p_normal_daily_minutes, p_weekend_days, p_weekend_is_overtime, p_max_open_hours, p_note,
    p_work_start, p_work_end, p_lunch_minutes,
    p_count_from_weekday, p_count_from_weekend, p_count_from_collective, p_count_from_national,
    p_overtime_deducts_lunch
  )
$$;

revoke all on function private.policy_for(date) from public, anon, authenticated;
revoke all on function private.activate_work_policy(uuid) from public, anon, authenticated;
revoke all on function private.delete_work_policy(uuid) from public, anon, authenticated;
revoke all on function private.add_work_policy(integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text, boolean) from public, anon, authenticated;

grant execute on function private.policy_for(date) to authenticated;
grant execute on function private.activate_work_policy(uuid) to authenticated;
grant execute on function private.delete_work_policy(uuid) to authenticated;
grant execute on function private.add_work_policy(integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text, boolean) to authenticated;

revoke all on function public.activate_work_policy(uuid) from public, anon;
revoke all on function public.add_work_policy(integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text, boolean) from public, anon;

grant execute on function public.activate_work_policy(uuid) to authenticated;
grant execute on function public.add_work_policy(integer, smallint[], boolean, integer, text, time, time, integer, text, text, text, text, boolean) to authenticated;
