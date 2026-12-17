alter table public.leave_types
  add column if not exists reason_required boolean not null default true,
  add column if not exists attachment_required boolean not null default false;

update public.leave_types set reason_required = false, updated_at = now() where code = 'annual';
update public.leave_types set attachment_required = true, updated_at = now() where code in ('sick', 'other');

alter table public.leave_requests alter column reason drop not null;
alter table public.leave_requests drop constraint if exists leave_requests_reason_check;
alter table public.leave_requests
  add constraint leave_requests_reason_check check (reason is null or char_length(btrim(reason)) between 1 and 500);

alter table public.leave_requests
  add column if not exists attachment_path text,
  add column if not exists attachment_name text,
  add column if not exists attachment_mime text,
  add column if not exists attachment_size bigint;

alter table public.leave_requests drop constraint if exists leave_requests_attachment_check;
alter table public.leave_requests
  add constraint leave_requests_attachment_check check (
    (attachment_path is null and attachment_name is null and attachment_mime is null and attachment_size is null)
    or (attachment_path is not null and attachment_name is not null)
  );

create unique index if not exists leave_requests_attachment_path_idx
  on public.leave_requests (attachment_path)
  where attachment_path is not null;

create or replace view public.leave_log
with (security_invoker = true)
as
select
  r.id,
  r.driver_id,
  d.full_name as driver_name,
  r.leave_type_id,
  t.code as leave_type_code,
  t.name_en as leave_type_name_en,
  t.name_id as leave_type_name_id,
  t.name_it as leave_type_name_it,
  r.start_date,
  r.end_date,
  r.end_date - r.start_date + 1 as day_count,
  r.reason,
  r.status,
  r.created_at,
  r.cancelled_at,
  r.cancelled_by,
  c.full_name as cancelled_by_name,
  r.cancel_reason,
  r.status = 'active'
    and r.start_date > (now() at time zone 'Asia/Jakarta')::date as driver_can_cancel,
  r.attachment_path,
  r.attachment_name,
  r.attachment_mime,
  r.attachment_size
from public.leave_requests r
join public.profiles d on d.id = r.driver_id
join public.leave_types t on t.id = r.leave_type_id
left join public.profiles c on c.id = r.cancelled_by;

revoke all on table public.leave_log from public, anon, authenticated;
grant select on table public.leave_log to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'leave-attachments',
  'leave-attachments',
  false,
  2097152,
  array['image/jpeg', 'image/png', 'application/pdf']
)
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists leave_attachments_insert on storage.objects;
create policy leave_attachments_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'leave-attachments'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select private.current_app_role()) = 'driver'
  );

drop policy if exists leave_attachments_select on storage.objects;
create policy leave_attachments_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'leave-attachments'
    and (
      (select private.current_app_role()) in ('director', 'admin')
      or (
        (storage.foldername(name))[1] = (select auth.uid())::text
        and (select private.current_app_role()) = 'driver'
      )
    )
  );

drop function if exists public.request_leave(uuid, uuid, date, date, text);
drop function if exists private.request_leave(uuid, uuid, date, date, text);

create or replace function private.request_leave(
  p_request_id uuid,
  p_leave_type_id uuid,
  p_start_date date,
  p_end_date date,
  p_reason text,
  p_attachment_path text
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
  v_path text := nullif(btrim(coalesce(p_attachment_path, '')), '');
  v_object storage.objects;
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
  if v_reason is null and v_type.reason_required then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  if char_length(coalesce(v_reason, '')) > 500 then
    raise exception 'reason_too_long' using errcode = '22023';
  end if;
  if v_path is null and v_type.attachment_required then
    raise exception 'attachment_required' using errcode = '22023';
  end if;
  if v_path is not null then
    if left(v_path, char_length(v_uid::text || '/' || p_request_id::text || '/'))
      <> v_uid::text || '/' || p_request_id::text || '/' then
      raise exception 'invalid_attachment' using errcode = '22023';
    end if;
    select * into v_object
    from storage.objects o
    where o.bucket_id = 'leave-attachments' and o.name = v_path;
    if not found then
      raise exception 'attachment_missing' using errcode = '22023';
    end if;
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

  insert into public.leave_requests (
    id, driver_id, leave_type_id, start_date, end_date, reason, created_by,
    attachment_path, attachment_name, attachment_mime, attachment_size
  )
  values (
    p_request_id, v_uid, p_leave_type_id, p_start_date, p_end_date, v_reason, v_uid,
    v_path,
    case when v_path is not null then regexp_replace(v_path, '^.*/', '') end,
    v_object.metadata ->> 'mimetype',
    (v_object.metadata ->> 'size')::bigint
  )
  returning * into v_row;

  return v_row;
end;
$$;

create or replace function public.request_leave(
  p_request_id uuid,
  p_leave_type_id uuid,
  p_start_date date,
  p_end_date date,
  p_reason text,
  p_attachment_path text
)
returns public.leave_requests
language sql
security invoker
set search_path = ''
as $$
  select * from private.request_leave(
    p_request_id, p_leave_type_id, p_start_date, p_end_date, p_reason, p_attachment_path
  )
$$;

create or replace function private.set_leave_type_requirements(
  p_leave_type_id uuid,
  p_reason_required boolean,
  p_attachment_required boolean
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
  if p_leave_type_id is null or p_reason_required is null or p_attachment_required is null then
    raise exception 'missing_argument' using errcode = '22004';
  end if;

  update public.leave_types
  set reason_required = p_reason_required,
      attachment_required = p_attachment_required,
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

create or replace function public.set_leave_type_requirements(
  p_leave_type_id uuid,
  p_reason_required boolean,
  p_attachment_required boolean
)
returns public.leave_types
language sql
security invoker
set search_path = ''
as $$
  select * from private.set_leave_type_requirements(p_leave_type_id, p_reason_required, p_attachment_required)
$$;

revoke all on function private.request_leave(uuid, uuid, date, date, text, text) from public, anon, authenticated;
revoke all on function private.set_leave_type_requirements(uuid, boolean, boolean) from public, anon, authenticated;

grant execute on function private.request_leave(uuid, uuid, date, date, text, text) to authenticated;
grant execute on function private.set_leave_type_requirements(uuid, boolean, boolean) to authenticated;

revoke all on function public.request_leave(uuid, uuid, date, date, text, text) from public, anon;
revoke all on function public.set_leave_type_requirements(uuid, boolean, boolean) from public, anon;

grant execute on function public.request_leave(uuid, uuid, date, date, text, text) to authenticated;
grant execute on function public.set_leave_type_requirements(uuid, boolean, boolean) to authenticated;

notify pgrst, 'reload schema';
