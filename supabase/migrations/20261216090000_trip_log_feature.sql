alter table public.feature_settings drop constraint feature_settings_key_check;
alter table public.feature_settings
  add constraint feature_settings_key_check
  check (feature_key in ('arrival', 'attendance', 'pickup_request', 'trip_log'));

insert into public.feature_settings (feature_key)
values ('trip_log')
on conflict (feature_key) do nothing;

create trigger shifts_guard_feature
  before insert on public.shifts
  for each row execute function private.guard_feature_enabled('trip_log');

create trigger pickup_arrivals_guard_trip_log
  before insert on public.pickup_arrivals
  for each row execute function private.guard_feature_enabled('trip_log');
