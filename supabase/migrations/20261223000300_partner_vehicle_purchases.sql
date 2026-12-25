-- Link every purchased vehicle to the partner who funded it.
alter table public.vehicles add column partner_id uuid references public.partners(id) on delete restrict;
create index vehicles_partner_id on public.vehicles (tenant_id, partner_id) where partner_id is not null;

drop policy partners_select on public.partners;
create policy partners_select on public.partners for select to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager', 'inventory_manager', 'accountant']));

drop policy partner_investments_select on public.partner_investments;
create policy partner_investments_select on public.partner_investments for select to authenticated
  using (private.has_role(tenant_id, array['showroom_owner', 'manager', 'inventory_manager', 'accountant']));
