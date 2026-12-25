-- Documents used for a sale, stored with the sold vehicle because a vehicle has one active sale.
alter table public.vehicle_documents drop constraint if exists vehicle_documents_kind_check;
alter table public.vehicle_documents add constraint vehicle_documents_kind_check check (
  kind in ('registration', 'token_tax', 'transfer_letter', 'invoice', 'customs', 'sale_agreement', 'cheque', 'stamp_paper', 'other')
);
