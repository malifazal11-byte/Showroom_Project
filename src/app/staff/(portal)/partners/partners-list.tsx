"use client";

import { useState } from "react";
import { Button } from "@/components/ui/button";
import { shortDate } from "@/lib/format";
import { InvestmentForm, PartnerForm } from "@/components/admin/partner-forms";
import type { Partner } from "@/lib/staff/partners";

export function PartnersList({ partners }: { partners: Partner[] }) {
  const [editing, setEditing] = useState<string | null>(null);
  const [investing, setInvesting] = useState<string | null>(null);
  if (!partners.length) return <p className="text-sm text-slate">No heads or partners have been added yet.</p>;
  return (
    <ul className="divide-y">
      {partners.map((partner) => (
        <li key={partner.id} className="py-4 first:pt-0 last:pb-0">
          {editing === partner.id ? (
            <PartnerForm partner={partner} onCancel={() => setEditing(null)} />
          ) : (
            <div className="flex flex-wrap items-start justify-between gap-4">
              <div className="min-w-0">
                <p className="font-semibold">{partner.name}</p>
                <p className="mt-1 text-sm text-slate">{partner.phone} · CNIC/ID: {partner.idCard}</p>
                <p className="mt-1 whitespace-pre-wrap text-sm text-slate">{partner.address}</p>
              </div>
              <div className="flex flex-wrap gap-2">
                <Button type="button" variant="gold" size="sm" onClick={() => { setInvesting(investing === partner.id ? null : partner.id); setEditing(null); }}>Add investment</Button>
                <Button type="button" variant="outline" size="sm" onClick={() => { setEditing(partner.id); setInvesting(null); }}>Edit</Button>
                <Button asChild type="button" variant="outline" size="sm"><a href={`/staff/partners/export?partner=${partner.id}`}>Download statement</a></Button>
                <Button asChild type="button" variant="gold" size="sm"><a href={`/staff/partners/${partner.id}/statement`}>View / PDF</a></Button>
              </div>
            </div>
          )}
          {editing !== partner.id && (
            <div className="mt-3 rounded-md border bg-paper px-3 py-2 text-sm">
              <div className="grid gap-2 sm:grid-cols-3">
                <div><span className="block text-xs text-slate">Total invested</span><span className="font-bold">PKR {Number(partner.totalInvestmentsPkr).toLocaleString("en-PK")}</span></div>
                <div><span className="block text-xs text-slate">Used in purchases</span><span className="font-bold">PKR {Number(partner.totalPurchasesPkr).toLocaleString("en-PK")}</span></div>
                <div><span className="block text-xs text-slate">Remaining balance</span><span className="font-bold text-good">PKR {Number(partner.balancePkr).toLocaleString("en-PK")}</span></div>
              </div>
            </div>
          )}
          {editing !== partner.id && investing === partner.id && (
            <InvestmentForm partnerId={partner.id} previous={partner.balancePkr} onCancel={() => setInvesting(null)} />
          )}
          {editing !== partner.id && partner.investments.length > 0 && (
            <details className="mt-3 text-sm">
              <summary className="cursor-pointer font-semibold text-slate">Investment history ({partner.investments.length})</summary>
              <ul className="mt-2 space-y-1 border-l-2 border-line pl-3">
                {partner.investments.map((investment) => (
                  <li key={investment.id} className="flex flex-wrap justify-between gap-2 text-slate">
                    <span>{shortDate(investment.investedOn)}{investment.note ? ` · ${investment.note}` : ""}</span>
                    <span className="font-semibold text-ink">+ PKR {Number(investment.amountPkr).toLocaleString("en-PK")}</span>
                  </li>
                ))}
              </ul>
            </details>
          )}
          {editing !== partner.id && partner.transactions.length > 0 && (
            <details className="mt-3 text-sm">
              <summary className="cursor-pointer font-semibold text-slate">Transaction ledger ({partner.transactions.length} cars)</summary>
              <div className="mt-2 overflow-x-auto rounded-md border">
                <table className="w-full min-w-[76rem] text-left text-sm">
                  <thead className="bg-paper text-slate"><tr><th className="px-3 py-2">Car</th><th className="px-3 py-2">Purchase / partner</th><th className="px-3 py-2">Purchase broker</th><th className="px-3 py-2">Sale</th><th className="px-3 py-2">Sale broker</th><th className="px-3 py-2">Expenses</th><th className="px-3 py-2 text-right">Net profit</th></tr></thead>
                  <tbody className="divide-y">{partner.transactions.map((t) => <tr key={t.vehicleId}><td className="px-3 py-2 font-semibold">{t.vehicleName}<span className="block text-xs font-normal text-slate">{t.saleStatus === "finalized" ? "Sold" : t.saleStatus ? "Sale in progress" : "In stock"}</span></td><td className="px-3 py-2">{t.purchaseDate ? shortDate(t.purchaseDate) : "—"}<span className="block font-semibold">PKR {Number(t.purchasePricePkr ?? 0).toLocaleString("en-PK")}</span></td><td className="px-3 py-2">PKR {Number(t.purchaseBrokerCommissionPkr).toLocaleString("en-PK")}</td><td className="px-3 py-2">{t.saleDate ? shortDate(t.saleDate) : "—"}<span className="block font-semibold">{t.salePricePkr ? `PKR ${Number(t.salePricePkr).toLocaleString("en-PK")}` : "Not sold"}</span></td><td className="px-3 py-2">PKR {Number(t.saleBrokerCommissionPkr).toLocaleString("en-PK")}</td><td className="px-3 py-2">PKR {Number(t.expensesPkr).toLocaleString("en-PK")}</td><td className={`px-3 py-2 text-right font-bold ${t.profitPkr && Number(t.profitPkr) < 0 ? "text-danger" : "text-good"}`}>{t.profitPkr == null ? "—" : `PKR ${Number(t.profitPkr).toLocaleString("en-PK")}`}</td></tr>)}</tbody>
                </table>
              </div>
            </details>
          )}
          {editing !== partner.id && partner.brokerPayments.length > 0 && (
            <details className="mt-3 text-sm"><summary className="cursor-pointer font-semibold text-slate">Payments deducted from this partner account ({partner.brokerPayments.length})</summary><ul className="mt-2 space-y-1 border-l-2 border-line pl-3">{partner.brokerPayments.map((p) => <li key={p.id} className="flex flex-wrap justify-between gap-2 text-slate"><span>{shortDate(p.paidOn)} · {p.brokerName}{p.note ? ` · ${p.note}` : ''}</span><span className="font-semibold text-danger">− PKR {Number(p.amountPkr).toLocaleString('en-PK')}</span></li>)}</ul></details>
          )}
        </li>
      ))}
    </ul>
  );
}
