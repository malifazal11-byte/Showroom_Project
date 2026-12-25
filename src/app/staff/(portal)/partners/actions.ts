"use server";

import { z } from 'zod';
import { act, type FormState } from '@/lib/staff/act';
import { callAs } from '@/lib/staff/session';

const text = (form: FormData, name: string) => String(form.get(name) ?? '').trim();
const uuid = z.uuid();
const partner = z.object({
  name: z.string().trim().min(2).max(120),
  phone: z.string().trim().regex(/^\+?[0-9 -]{7,20}$/, 'Enter a valid phone number.'),
  idCard: z.string().trim().min(5).max(30),
  address: z.string().trim().min(3).max(300),
});
const investment = z.object({
  amountPkr: z.string().regex(/^(?!0+(\.0+)?$)\d{1,12}(\.\d{1,2})?$/, 'Enter a valid positive amount.'),
  investedOn: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Choose the investment date.'),
  note: z.string().max(300).optional(),
});

export async function savePartner(_: FormState, form: FormData): Promise<FormState> {
  const id = text(form, 'id');
  const data = partner.safeParse({ name: text(form, 'name'), phone: text(form, 'phone'), idCard: text(form, 'idCard'), address: text(form, 'address') });
  if (!data.success) {
    const first = data.error.issues[0];
    return { error: first?.message ?? 'Please complete all partner details.', at: Date.now() };
  }
  if (id && !uuid.safeParse(id).success) return { error: 'Please reload the page and try again.', at: Date.now() };
  return act(async ({ access }) => {
    await callAs(access, id ? `/partners/${id}` : '/partners', { method: id ? 'PATCH' : 'POST', body: data.data });
    return { message: id ? 'Partner details updated.' : 'Partner added.' };
  }, 'Only the owner or general manager can manage partners.', { site: false });
}

export async function addInvestment(_: FormState, form: FormData): Promise<FormState> {
  const id = uuid.safeParse(text(form, 'partnerId'));
  const data = investment.safeParse({ amountPkr: text(form, 'amountPkr'), investedOn: text(form, 'investedOn'), note: text(form, 'note') || undefined });
  if (!id.success || !data.success) {
    const first = data.success ? undefined : data.error.issues[0];
    return { error: first?.message ?? 'Please enter a valid investment amount and date.', at: Date.now() };
  }
  return act(async ({ access }) => {
    await callAs(access, `/partners/${id.data}/investments`, { method: 'POST', body: data.data });
    return { message: 'Investment added.' };
  }, 'Only the owner or general manager can add investments.', { site: false });
}
