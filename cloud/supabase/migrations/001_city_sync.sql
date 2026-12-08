-- TIGER CITY 3D Supabase schema: authenticated, per-player city saves.
-- Apply with the Supabase SQL editor or Supabase CLI migrations.
create table if not exists public.city_saves (
    user_id uuid not null references auth.users(id) on delete cascade,
    slot text not null,
    payload jsonb not null,
    version bigint not null default 1,
    updated_at timestamptz not null default now(),
    primary key (user_id, slot)
);

create table if not exists public.city_sync_operations (
    user_id uuid not null references auth.users(id) on delete cascade,
    operation_id text not null,
    slot text not null,
    resulting_version bigint not null,
    created_at timestamptz not null default now(),
    primary key (user_id, operation_id)
);

create table if not exists public.city_save_backups (
    backup_id bigserial primary key,
    user_id uuid not null references auth.users(id) on delete cascade,
    slot text not null,
    payload jsonb not null,
    version bigint not null,
    backed_up_at timestamptz not null default now(),
    unique (user_id, slot, version)
);

alter table public.city_saves enable row level security;
alter table public.city_sync_operations enable row level security;
alter table public.city_save_backups enable row level security;

drop policy if exists "players manage their own city saves" on public.city_saves;
create policy "players manage their own city saves"
on public.city_saves for all to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

drop policy if exists "players read their own sync operations" on public.city_sync_operations;
create policy "players read their own sync operations"
on public.city_sync_operations for select to authenticated
using (user_id = (select auth.uid()));

drop policy if exists "players record their own sync operations" on public.city_sync_operations;
create policy "players record their own sync operations"
on public.city_sync_operations for insert to authenticated
with check (user_id = (select auth.uid()));

drop policy if exists "players read their own city backups" on public.city_save_backups;
create policy "players read their own city backups"
on public.city_save_backups for select to authenticated
using (user_id = (select auth.uid()));

drop policy if exists "players create their own city backups" on public.city_save_backups;
create policy "players create their own city backups"
on public.city_save_backups for insert to authenticated
with check (user_id = (select auth.uid()));

grant select, insert on public.city_save_backups to authenticated;
grant usage, select on sequence public.city_save_backups_backup_id_seq to authenticated;
grant select, insert, update on public.city_saves to authenticated;
grant select, insert on public.city_sync_operations to authenticated;

create or replace function public.sync_city_save(
    p_operation_id text,
    p_slot text,
    p_payload jsonb,
    p_base_version bigint
) returns jsonb
language plpgsql
security invoker
set search_path = public
as $$
declare
    v_user_id uuid := auth.uid();
    v_current_version bigint := 0;
    v_current_payload jsonb;
    v_new_version bigint;
    v_existing_version bigint;
begin
    if v_user_id is null then
        raise exception 'authentication required' using errcode = '28000';
    end if;
    if p_operation_id is null or length(p_operation_id) < 8 or length(p_operation_id) > 160 then
        raise exception 'invalid operation id' using errcode = '22023';
    end if;
    if p_slot is null or length(p_slot) < 1 or length(p_slot) > 64 or p_payload is null then
        raise exception 'invalid city save input' using errcode = '22023';
    end if;

    perform pg_advisory_xact_lock(hashtextextended(v_user_id::text || ':' || p_slot, 0));

    select resulting_version into v_existing_version
    from public.city_sync_operations
    where user_id = v_user_id and operation_id = p_operation_id;

    if found then
        return jsonb_build_object('status', 'duplicate', 'version', v_existing_version);
    end if;

    select version, payload into v_current_version, v_current_payload
    from public.city_saves
    where user_id = v_user_id and slot = p_slot
    for update;

    v_current_version := coalesce(v_current_version, 0);
    if v_current_version <> p_base_version then
        return jsonb_build_object(
            'status', 'conflict',
            'version', v_current_version,
            'payload', v_current_payload
        );
    end if;

    if v_current_version > 0 then
        insert into public.city_save_backups(user_id, slot, payload, version, backed_up_at)
        values (v_user_id, p_slot, v_current_payload, v_current_version, now())
        on conflict (user_id, slot, version) do nothing;
    end if;

    v_new_version := v_current_version + 1;
    insert into public.city_saves(user_id, slot, payload, version, updated_at)
    values (v_user_id, p_slot, p_payload, v_new_version, now())
    on conflict (user_id, slot) do update
    set payload = excluded.payload,
        version = excluded.version,
        updated_at = excluded.updated_at;

    insert into public.city_sync_operations(user_id, operation_id, slot, resulting_version)
    values (v_user_id, p_operation_id, p_slot, v_new_version);

    return jsonb_build_object('status', 'synced', 'version', v_new_version);
end;
$$;

revoke all on function public.sync_city_save(text, text, jsonb, bigint) from public, anon;
grant execute on function public.sync_city_save(text, text, jsonb, bigint) to authenticated;
