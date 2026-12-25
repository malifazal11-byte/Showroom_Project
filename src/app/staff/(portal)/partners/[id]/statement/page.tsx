import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BackLink } from '@/components/admin/back-link';
import { AdminHeading, Panel } from '@/components/admin/parts';
import { PrintButton } from '@/components/admin/print-button';
import { pkrFull } from '@/lib/format';
import { getPartners } from '@/lib/staff/partners';

export const metadata: Metadata = { title: 'Partner statement' };
const date = (v: string | null) => v ? new Intl.DateTimeFormat('en-GB', { day: '2-digit', month: 'short', year: 'numeric', timeZone: 'UTC' }).format(new Date(v)) : '—';

export default async function PartnerStatement({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const partner = (await getPartners()).find((p) => p.id === id);
  if (!partner) notFound();
  const invested = Number(partner.totalInvestmentsPkr);
  const spent = Number(partner.totalPurchasesPkr);
  const realized = partner.transactions.reduce((n, t) => n + Number(t.profitPkr ?? 0), 0);
  return <>
    <div className="print:hidden"><BackLink href="/staff/partners">Heads / partners</BackLink></div>
    <AdminHeading title={`${partner.name} — Partner statement`} action={<div className="print:hidden"><PrintButton /></div>}>
      Complete investment and car transaction statement
    </AdminHeading>
    <article className="space-y-5 rounded-lg border bg-white p-5 sm:p-8 print:border-0 print:p-0">
      <header className="border-b pb-5"><h2 className="text-xl font-extrabold">{partner.name}</h2><p className="mt-1 text-sm text-slate">{partner.phone} · CNIC/ID: {partner.idCard}</p><p className="text-sm text-slate">{partner.address}</p></header>
      <div className="grid gap-px overflow-hidden rounded-lg border bg-line sm:grid-cols-4">
        {[['Total investment', invested], ['Used in purchases', spent], ['Remaining balance', Number(partner.balancePkr)], ['Realized profit', realized]].map(([label, value]) => <div key={String(label)} className="bg-paper p-4"><p className="text-sm text-slate">{label}</p><p className="mt-1 text-lg font-extrabold">{pkrFull(Number(value))}</p></div>)}
      </div>
      <Panel title="Investment history">
        {partner.investments.length ? <table className="w-full text-left text-sm"><thead><tr className="border-b text-slate"><th className="py-2">Date</th><th className="py-2 text-right">Amount</th><th className="py-2">Note</th></tr></thead><tbody>{partner.investments.map((i) => <tr key={i.id} className="border-b last:border-0"><td className="py-2">{date(i.investedOn)}</td><td className="py-2 text-right font-semibold">{pkrFull(Number(i.amountPkr))}</td><td className="py-2">{i.note || '—'}</td></tr>)}</tbody></table> : <p className="text-sm text-slate">No investments recorded.</p>}
      </Panel>
      <Panel title="Broker payments deducted from partner account">
        {partner.brokerPayments.length ? <table className="w-full text-left text-sm"><thead><tr className="border-b text-slate"><th className="py-2">Date</th><th className="py-2">Broker</th><th className="py-2">Note</th><th className="py-2 text-right">Amount</th></tr></thead><tbody>{partner.brokerPayments.map((p) => <tr key={p.id} className="border-b last:border-0"><td className="py-2">{date(p.paidOn)}</td><td className="py-2">{p.brokerName}</td><td className="py-2">{p.note || '—'}</td><td className="py-2 text-right font-semibold text-danger">− {pkrFull(Number(p.amountPkr))}</td></tr>)}</tbody></table> : <p className="text-sm text-slate">No broker payments have been assigned to this partner.</p>}
      </Panel>
      <Panel title="Car transaction details" note="Profit = sale price − purchase price − expenses − purchase broker commission − sale broker commission.">
        {partner.transactions.length ? <div className="overflow-x-auto"><table className="w-full min-w-[68rem] text-left text-sm"><thead><tr className="border-b text-slate"><th className="py-2 pr-3">Car / status</th><th className="py-2 pr-3">Purchase date</th><th className="py-2 pr-3 text-right">Purchase price</th><th className="py-2 pr-3 text-right">Purchase broker</th><th className="py-2 pr-3">Sale date</th><th className="py-2 pr-3 text-right">Sale price</th><th className="py-2 pr-3 text-right">Sale broker</th><th className="py-2 pr-3 text-right">Expenses</th><th className="py-2 text-right">Net profit</th></tr></thead><tbody>{partner.transactions.map((t) => <tr key={t.vehicleId} className="border-b last:border-0"><td className="py-3 pr-3 font-semibold">{t.vehicleName}<span className="block text-xs font-normal text-slate">{t.saleStatus === 'finalized' ? 'Sold' : t.saleStatus ? 'Sale in progress' : 'In stock'}</span></td><td className="py-3 pr-3">{date(t.purchaseDate)}</td><td className="py-3 pr-3 text-right">{pkrFull(Number(t.purchasePricePkr ?? 0))}</td><td className="py-3 pr-3 text-right">{pkrFull(Number(t.purchaseBrokerCommissionPkr))}</td><td className="py-3 pr-3">{date(t.saleDate)}</td><td className="py-3 pr-3 text-right">{t.salePricePkr ? pkrFull(Number(t.salePricePkr)) : '—'}</td><td className="py-3 pr-3 text-right">{pkrFull(Number(t.saleBrokerCommissionPkr))}</td><td className="py-3 pr-3 text-right">{pkrFull(Number(t.expensesPkr))}</td><td className={`py-3 text-right font-bold ${t.profitPkr && Number(t.profitPkr) < 0 ? 'text-danger' : 'text-good'}`}>{t.profitPkr == null ? '—' : pkrFull(Number(t.profitPkr))}</td></tr>)}</tbody></table></div> : <p className="text-sm text-slate">No partner-funded cars recorded.</p>}
      </Panel>
      <p className="text-xs text-slate">Printed on {date(new Date().toISOString())}. This statement is for internal showroom records.</p>
    </article>
  </>;
}
