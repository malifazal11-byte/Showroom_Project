"use client";
import { useActionState } from 'react';
import { saveBroker, payBroker } from '@/app/staff/(portal)/brokers/actions';
import type { Broker } from '@/lib/staff/brokers';
import type { FormState } from '@/lib/staff/act';
import { Button } from '@/components/ui/button';
import { Field, Input, Select, Textarea } from '@/components/ui/field';
import { Options } from './lead-forms';
import { Message } from './auth-forms';
const start: FormState = {};
export function BrokerForm({ broker, onCancel }: { broker?: Partial<Broker>; onCancel?: () => void }) {
  const [state, action, pending] = useActionState(saveBroker, start);
  return <form action={action} className="space-y-4">{broker?.id && <input type="hidden" name="id" value={broker.id} />}<Message state={state} /><Field id="broker-name" label="Broker name" required><Input id="broker-name" name="name" required maxLength={120} defaultValue={broker?.name ?? ''} /></Field><Field id="broker-phone" label="Phone number" required><Input id="broker-phone" name="phone" type="tel" required maxLength={20} defaultValue={broker?.phone ?? ''} /></Field><Field id="broker-id-card" label="CNIC / ID card" required><Input id="broker-id-card" name="idCard" required maxLength={30} defaultValue={broker?.idCard ?? ''} /></Field><Field id="broker-address" label="Address" required><Textarea id="broker-address" name="address" required maxLength={300} rows={3} defaultValue={broker?.address ?? ''} /></Field><div className="flex gap-2"><Button type="submit" variant="gold" disabled={pending}>{pending ? 'Saving…' : broker?.id ? 'Save changes' : 'Add broker'}</Button>{onCancel && <Button type="button" variant="outline" onClick={onCancel}>Cancel</Button>}</div></form>;
}
export function BrokerPaymentForm({ brokerId, balance, partners = [], onCancel }: { brokerId: string; balance: string; partners?: { id: string; name: string }[]; onCancel?: () => void }) {
  const [state, action, pending] = useActionState(payBroker, start);
  return <form action={action} className="mt-3 rounded-md bg-paper p-4"><input type="hidden" name="brokerId" value={brokerId} /><Message state={state} /><div className="grid gap-3 sm:grid-cols-3"><Field id={`broker-balance-${brokerId}`} label="Current payable"><Input id={`broker-balance-${brokerId}`} value={`PKR ${Number(balance).toLocaleString('en-PK')}`} readOnly className="bg-paper" /></Field><Field id={`broker-payment-${brokerId}`} label="Paid commission (PKR)" required><Input id={`broker-payment-${brokerId}`} name="amountPkr" type="number" min="1" step="0.01" max={balance} required /></Field><Field id={`broker-paid-on-${brokerId}`} label="Paid on" required><Input id={`broker-paid-on-${brokerId}`} name="paidOn" type="date" defaultValue={new Date().toISOString().slice(0, 10)} required /></Field><Field id={`broker-from-${brokerId}`} label="Paid from partner"><Select id={`broker-from-${brokerId}`} name="partnerId"><option value="">Showroom funds / not assigned</option><Options choices={partners.map((p) => ({ id: p.id, label: p.name }))} /></Select></Field><Field id={`broker-note-${brokerId}`} label="Note"><Input id={`broker-note-${brokerId}`} name="note" maxLength={300} /></Field></div><div className="mt-3 flex gap-2"><Button type="submit" variant="gold" disabled={pending}>{pending ? 'Saving…' : 'Record payment'}</Button>{onCancel && <Button type="button" variant="outline" onClick={onCancel}>Cancel</Button>}</div></form>;
}
