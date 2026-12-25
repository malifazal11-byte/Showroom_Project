-- Money partners put into the showroom for purchasing stock.
create table public.partner_investments (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants(id) on delete cascade,
  partner_id uuid not null references public.partners(id) on delete cascade,
  amount_pkr numeric(14,2) not null check (amount_pkr > 0),
  invested_on date not null default current_date,
  note text check (note is null or length(trim(note)) <= 300),
  created_at timestamptz not null default now()
);

create index partner_investments_partner_date on public.partner_investments (tenant_id, partner_id, invested_on desc, created_at desc);

alter table public.partner_investments enable row level security;

create policy partner_investments_select on public.partner_investments for select to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager']));
create policy partner_investments_insert on public.partner_investments for insert to authenticated
  with check (private.has_role(tenant_id, array['showroom_owner', 'manager']));
create policy partner_investments_update on public.partner_investments for update to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager']))
  with check (private.has_role(tenant_id, array['showroom_owner', 'manager']));
create policy partner_investments_delete on public.partner_investments for delete to authenticated
  using (private.has_role(tenant_id, array['showroom_owner']));

grant select, insert, update, delete on public.partner_investments to authenticated;
