-- Brokers and their commission ledger.
create table public.brokers (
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

create table public.broker_payments (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  broker_id uuid not null references public.brokers(id) on delete cascade,
  amount_pkr numeric(14,2) not null check (amount_pkr > 0),
  paid_on date not null default current_date,
  note text check (note is null or length(trim(note)) <= 300),
  created_at timestamptz not null default now()
);

alter table public.vehicles add column broker_id uuid references public.brokers(id) on delete restrict;
alter table public.vehicles add column broker_commission_pkr numeric(14,2) check (broker_commission_pkr is null or broker_commission_pkr >= 0);
alter table public.sales add column broker_id uuid references public.brokers(id) on delete restrict;
alter table public.sales add column broker_commission_pkr numeric(14,2) check (broker_commission_pkr is null or broker_commission_pkr >= 0);

create index brokers_tenant_name on public.brokers (tenant_id, lower(name));
create index broker_payments_broker_date on public.broker_payments (tenant_id, broker_id, paid_on desc);

alter table public.brokers enable row level security;
alter table public.broker_payments enable row level security;

create policy brokers_select on public.brokers for select to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager', 'inventory_manager', 'accountant', 'sales_rep']));
create policy brokers_insert on public.brokers for insert to authenticated
  with check (private.has_role(tenant_id, array['showroom_owner', 'manager']));
create policy brokers_update on public.brokers for update to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager']))
  with check (private.has_role(tenant_id, array['showroom_owner', 'manager']));
create policy brokers_delete on public.brokers for delete to authenticated
  using (private.has_role(tenant_id, array['showroom_owner']));

create policy broker_payments_select on public.broker_payments for select to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager', 'accountant']));
create policy broker_payments_insert on public.broker_payments for insert to authenticated
  with check (private.has_role(tenant_id, array['showroom_owner', 'manager', 'accountant']));
create policy broker_payments_update on public.broker_payments for update to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager', 'accountant']))
  with check (private.has_role(tenant_id, array['showroom_owner', 'manager', 'accountant']));
create policy broker_payments_delete on public.broker_payments for delete to authenticated
  using (private.has_role(tenant_id, array['showroom_owner']));

grant select, insert, update, delete on public.brokers, public.broker_payments to authenticated;
