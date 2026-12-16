create table public.feature_settings (
  feature_key text primary key,
  is_enabled boolean not null default true,
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id) on delete set null,
  constraint feature_settings_key_check check (feature_key in ('arrival', 'attendance', 'pickup_request'))
);

insert into public.feature_settings (feature_key, is_enabled)
select 'arrival', coalesce((select s.arrival_enabled from public.app_settings s where s.id), true)
on conflict (feature_key) do nothing;

insert into public.feature_settings (feature_key)
values ('attendance'), ('pickup_request')
on conflict (feature_key) do nothing;

alter table public.feature_settings enable row level security;

create policy feature_settings_select on public.feature_settings
  for select to authenticated
  using ((select private.current_app_role()) is not null);

revoke all on table public.feature_settings from public, anon, authenticated;
grant select on table public.feature_settings to authenticated;

create or replace function private.set_feature_enabled(p_feature_key text, p_enabled boolean)
returns public.feature_settings
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.feature_settings;
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_feature_key is null or p_enabled is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  update public.feature_settings
  set is_enabled = p_enabled,
      updated_at = now(),
      updated_by = auth.uid()
  where feature_key = p_feature_key
  returning * into v_row;

  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;

  return v_row;
end;
$$;

create or replace function public.set_feature_enabled(p_feature_key text, p_enabled boolean)
returns public.feature_settings
language sql
security invoker
set search_path = ''
as $$
  select * from private.set_feature_enabled(p_feature_key, p_enabled)
$$;

create or replace function private.guard_feature_enabled()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not coalesce(
    (select f.is_enabled from public.feature_settings f where f.feature_key = tg_argv[0]),
    true
  ) then
    raise exception 'feature_disabled' using errcode = 'P0001', detail = tg_argv[0];
  end if;
  return new;
end;
$$;

drop trigger if exists pickup_arrivals_guard_enabled on public.pickup_arrivals;
drop function if exists private.guard_arrival_enabled();
drop function if exists public.set_arrival_enabled(boolean);
drop function if exists private.set_arrival_enabled(boolean);
drop table if exists public.app_settings;

create trigger pickup_arrivals_guard_feature
  before insert on public.pickup_arrivals
  for each row execute function private.guard_feature_enabled('arrival');

create trigger attendance_guard_feature
  before insert on public.attendance
  for each row execute function private.guard_feature_enabled('attendance');

create trigger pickup_requests_guard_feature
  before insert on public.pickup_requests
  for each row execute function private.guard_feature_enabled('pickup_request');

revoke all on function private.set_feature_enabled(text, boolean) from public, anon, authenticated;
revoke all on function private.guard_feature_enabled() from public, anon, authenticated;
grant execute on function private.set_feature_enabled(text, boolean) to authenticated;

revoke all on function public.set_feature_enabled(text, boolean) from public, anon;
grant execute on function public.set_feature_enabled(text, boolean) to authenticated;
