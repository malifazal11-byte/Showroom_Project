"use server";
import { z } from 'zod';
import { act, type FormState } from '@/lib/staff/act';
import { callAs } from '@/lib/staff/session';
const text = (f: FormData, n: string) => String(f.get(n) ?? '').trim();
const uuid = z.uuid();
const broker = z.object({ name: z.string().trim().min(2).max(120), phone: z.string().trim().regex(/^\+?[0-9 -]{7,20}$/, 'Enter a valid phone number.'), idCard: z.string().trim().min(5).max(30), address: z.string().trim().min(3).max(300) });
const payment = z.object({ amountPkr: z.string().regex(/^(?!0+(\.0+)?$)\d{1,12}(\.\d{1,2})?$/, 'Enter a valid positive amount.'), paidOn: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Choose the payment date.'), note: z.string().max(300).optional() });
export async function saveBroker(_: FormState, form: FormData): Promise<FormState> {
  const id = text(form, 'id');
  const data = broker.safeParse({ name: text(form, 'name'), phone: text(form, 'phone'), idCard: text(form, 'idCard'), address: text(form, 'address') });
  if (!data.success) return { error: data.error.issues[0]?.message ?? 'Please complete the broker details.', at: Date.now() };
  if (id && !uuid.safeParse(id).success) return { error: 'Please reload the page and try again.', at: Date.now() };
  return act(async ({ access }) => { await callAs(access, id ? `/brokers/${id}` : '/brokers', { method: id ? 'PATCH' : 'POST', body: data.data }); return { message: id ? 'Broker details updated.' : 'Broker added.' }; }, 'Only the owner or general manager can manage brokers.', { site: false });
}
export async function payBroker(_: FormState, form: FormData): Promise<FormState> {
  const id = uuid.safeParse(text(form, 'brokerId'));
  const data = payment.safeParse({ amountPkr: text(form, 'amountPkr'), paidOn: text(form, 'paidOn'), note: text(form, 'note') || undefined });
  if (!id.success || !data.success) return { error: data.success ? 'Invalid broker.' : data.error.issues[0]?.message ?? 'Enter a valid payment.', at: Date.now() };
  const partnerId = text(form, 'partnerId');
  if (partnerId && !uuid.safeParse(partnerId).success) return { error: 'Please choose a valid partner.', at: Date.now() };
  return act(async ({ access }) => { await callAs(access, `/brokers/${id.data}/payments`, { method: 'POST', body: { ...data.data, ...(partnerId && { partnerId }) } }); return { message: 'Commission payment recorded.' }; }, 'Only finance staff can record broker payments.', { site: false });
}
