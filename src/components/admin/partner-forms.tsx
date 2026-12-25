"use client";

import { useActionState } from "react";
import { addInvestment, savePartner } from "@/app/staff/(portal)/partners/actions";
import type { FormState } from "@/lib/staff/act";
import { Button } from "@/components/ui/button";
import { Field, Input, Textarea } from "@/components/ui/field";
import { Message } from "./auth-forms";

const start: FormState = {};

type PartnerValues = { id?: string; name?: string; phone?: string; idCard?: string; address?: string };

export function PartnerForm({ partner, onCancel }: { partner?: PartnerValues; onCancel?: () => void }) {
  const [state, action, pending] = useActionState(savePartner, start);
  return (
    <form action={action} className="space-y-4">
      {partner?.id && <input type="hidden" name="id" value={partner.id} />}
      <Message state={state} />
      <Field id="partner-name" label="Head / partner name" required>
        <Input id="partner-name" name="name" required maxLength={120} defaultValue={partner?.name ?? ""} placeholder="e.g. Muhammad Ali" />
      </Field>
      <Field id="partner-phone" label="Phone number" required>
        <Input id="partner-phone" name="phone" type="tel" inputMode="tel" autoComplete="tel" required maxLength={20} defaultValue={partner?.phone ?? ""} placeholder="0321 8671155" />
      </Field>
      <Field id="partner-id-card" label="CNIC / ID card" required>
        <Input id="partner-id-card" name="idCard" required maxLength={30} defaultValue={partner?.idCard ?? ""} placeholder="35202-1234567-1" />
      </Field>
      <Field id="partner-address" label="Address" required>
        <Textarea id="partner-address" name="address" required maxLength={300} rows={3} defaultValue={partner?.address ?? ""} placeholder="Complete residential or office address" />
      </Field>
      <div className="flex flex-wrap gap-2">
        <Button type="submit" variant="gold" disabled={pending}>
          {pending ? "Saving…" : partner?.id ? "Save changes" : "Add partner"}
        </Button>
        {onCancel && <Button type="button" variant="outline" onClick={onCancel}>Cancel</Button>}
      </div>
    </form>
  );
}

export function InvestmentForm({ partnerId, previous, onCancel }: { partnerId: string; previous: string; onCancel?: () => void }) {
  const [state, action, pending] = useActionState(addInvestment, start);
  return (
    <form action={action} className="mt-4 rounded-md bg-paper p-4">
      <input type="hidden" name="partnerId" value={partnerId} />
      <Message state={state} />
      <div className="grid gap-3 sm:grid-cols-2">
        <Field id={`previous-${partnerId}`} label="Previous balance">
          <Input id={`previous-${partnerId}`} value={`PKR ${Number(previous).toLocaleString("en-PK")}`} readOnly className="bg-paper" />
        </Field>
        <Field id={`amount-${partnerId}`} label="New investment (PKR)" required>
          <Input id={`amount-${partnerId}`} name="amountPkr" type="number" min="1" step="0.01" required placeholder="500000" />
        </Field>
        <Field id={`date-${partnerId}`} label="Investment date" required>
          <Input id={`date-${partnerId}`} name="investedOn" type="date" required defaultValue={new Date().toISOString().slice(0, 10)} />
        </Field>
        <Field id={`note-${partnerId}`} label="Note (optional)">
          <Input id={`note-${partnerId}`} name="note" maxLength={300} placeholder="For vehicle purchase" />
        </Field>
      </div>
      <p className="mt-3 text-xs text-slate">New total will be previous balance plus this investment.</p>
      <div className="mt-3 flex flex-wrap gap-2">
        <Button type="submit" variant="gold" disabled={pending}>{pending ? "Adding…" : "Add investment"}</Button>
        {onCancel && <Button type="button" variant="outline" onClick={onCancel}>Cancel</Button>}
      </div>
    </form>
  );
}
