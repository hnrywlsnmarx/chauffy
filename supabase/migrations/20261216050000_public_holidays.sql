create table public.public_holidays (
  id uuid primary key default gen_random_uuid(),
  holiday_date date not null unique,
  name text not null,
  kind text not null,
  created_by uuid references public.profiles (id) on delete set null default auth.uid(),
  created_at timestamptz not null default now(),
  constraint public_holidays_name_check check (char_length(btrim(name)) between 1 and 120),
  constraint public_holidays_kind_check check (kind in ('national', 'collective'))
);

alter table public.public_holidays enable row level security;

create policy public_holidays_select on public.public_holidays
  for select to authenticated
  using ((select private.current_app_role()) is not null);

create policy public_holidays_insert on public.public_holidays
  for insert to authenticated
  with check ((select private.current_app_role()) = 'admin');

create policy public_holidays_update on public.public_holidays
  for update to authenticated
  using ((select private.current_app_role()) = 'admin')
  with check ((select private.current_app_role()) = 'admin');

create policy public_holidays_delete on public.public_holidays
  for delete to authenticated
  using ((select private.current_app_role()) = 'admin');

revoke all on table public.public_holidays from public, anon, authenticated;
grant select, insert, update, delete on table public.public_holidays to authenticated;
