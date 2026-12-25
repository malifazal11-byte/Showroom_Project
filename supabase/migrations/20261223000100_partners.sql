-- Internal showroom heads/partners.
create table public.partners (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  name text not null check (length(trim(name)) between 2 and 120),
  phone text not null check (length(trim(phone)) between 7 and 20),
  id_card text not null check (length(trim(id_card)) between 5 and 30),
  address text not null check (length(trim(address)) between 3 and 300),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (tenant_id, id_card)
);

create index partners_tenant_name on public.partners (tenant_id, lower(name));

alter table public.partners enable row level security;

create policy partners_select on public.partners for select to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager']));
create policy partners_insert on public.partners for insert to authenticated
  with check (private.has_role(tenant_id, array['showroom_owner', 'manager']));
create policy partners_update on public.partners for update to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager']))
  with check (private.has_role(tenant_id, array['showroom_owner', 'manager']));
create policy partners_delete on public.partners for delete to authenticated
  using (private.has_role(tenant_id, array['showroom_owner']));

grant select, insert, update, delete on public.partners to authenticated;
