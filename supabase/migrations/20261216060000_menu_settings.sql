create table public.menu_settings (
  menu_key text primary key,
  is_visible boolean not null default true,
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles (id) on delete set null,
  constraint menu_settings_key_check check (menu_key in ('dashboard', 'shifts', 'rekap'))
);

insert into public.menu_settings (menu_key)
values ('dashboard'), ('shifts'), ('rekap')
on conflict (menu_key) do nothing;

alter table public.menu_settings enable row level security;

create policy menu_settings_select on public.menu_settings
  for select to authenticated
  using ((select private.current_app_role()) is not null);

revoke all on table public.menu_settings from public, anon, authenticated;
grant select on table public.menu_settings to authenticated;

create or replace function private.set_menu_visible(p_menu_key text, p_visible boolean)
returns public.menu_settings
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_row public.menu_settings;
begin
  if private.current_app_role() is distinct from 'admin' then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_menu_key is null or p_visible is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  perform 1 from public.menu_settings for update;

  update public.menu_settings
  set is_visible = p_visible,
      updated_at = now(),
      updated_by = auth.uid()
  where menu_key = p_menu_key
  returning * into v_row;

  if not found then
    raise exception 'not_found' using errcode = 'P0002';
  end if;
  if not exists (select 1 from public.menu_settings m where m.is_visible) then
    raise exception 'last_visible_menu' using errcode = '22023';
  end if;

  return v_row;
end;
$$;

create or replace function public.set_menu_visible(p_menu_key text, p_visible boolean)
returns public.menu_settings
language sql
security invoker
set search_path = ''
as $$
  select * from private.set_menu_visible(p_menu_key, p_visible)
$$;

revoke all on function private.set_menu_visible(text, boolean) from public, anon, authenticated;
grant execute on function private.set_menu_visible(text, boolean) to authenticated;

revoke all on function public.set_menu_visible(text, boolean) from public, anon;
grant execute on function public.set_menu_visible(text, boolean) to authenticated;
