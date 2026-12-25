-- Track which partner's funds were used when a broker commission is paid.
alter table public.broker_payments add column partner_id uuid references public.partners(id) on delete restrict;
create index broker_payments_partner_date on public.broker_payments (tenant_id, partner_id, paid_on desc) where partner_id is not null;
