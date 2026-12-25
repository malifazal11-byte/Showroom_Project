import type { NextRequest } from 'next/server';
import { can } from '@/lib/staff/roles';
import { callAs, requireStaff } from '@/lib/staff/session';
import type { Partner } from '@/lib/staff/partners';
import { shortDate } from '@/lib/format';

const cell = (v: unknown) => {
  if (v === null || v === undefined) return '';
  const s = String(v);
  return `"${s.replace(/"/g, '""')}"`;
};
const csv = (rows: unknown[][]) => `\ufeff${rows.map((r) => r.map(cell).join(',')).join('\r\n')}\r\n`;

export async function GET(req: NextRequest) {
  const { access, role } = await requireStaff();
  if (!can.viewTeam(role)) return new Response('Not allowed', { status: 403 });
  const id = req.nextUrl.searchParams.get('partner');
  if (!id) return new Response('Choose a partner', { status: 400 });
  const partners = await callAs<Partner[]>(access, '/partners');
  const partner = partners.find((p) => p.id === id);
  if (!partner) return new Response('Partner not found', { status: 404 });
  const rows: unknown[][] = [
    ['Partner statement', partner.name],
    ['Generated', shortDate(new Date().toISOString())],
    [],
    ['Investment date', 'Investment amount (PKR)', 'Investment note'],
    ...partner.investments.map((i) => [shortDate(i.investedOn), Number(i.amountPkr), i.note]),
    [],
    ['Broker payments deducted', 'Date', 'Broker', 'Amount (PKR)', 'Note'],
    ...partner.brokerPayments.map((p) => ['Broker payment', shortDate(p.paidOn), p.brokerName, Number(p.amountPkr), p.note]),
    [],
    ['Car', 'Purchase date', 'Purchase price (PKR)', 'Purchase broker commission (PKR)', 'Sale date', 'Sale price (PKR)', 'Sale broker commission (PKR)', 'Expenses (PKR)', 'Net profit (PKR)', 'Status'],
    ...partner.transactions.map((t) => [t.vehicleName, t.purchaseDate ? shortDate(t.purchaseDate) : '', Number(t.purchasePricePkr ?? 0), Number(t.purchaseBrokerCommissionPkr), t.saleDate ? shortDate(t.saleDate) : '', t.salePricePkr ? Number(t.salePricePkr) : null, Number(t.saleBrokerCommissionPkr), Number(t.expensesPkr), t.profitPkr == null ? null : Number(t.profitPkr), t.saleStatus === 'finalized' ? 'Sold' : t.saleStatus ? 'Sale in progress' : 'In stock']),
  ];
  return new Response(csv(rows), { headers: { 'content-type': 'text/csv; charset=utf-8', 'content-disposition': `attachment; filename="${partner.name.replace(/[^a-z0-9]+/gi, '-').toLowerCase()}-statement.csv"`, 'cache-control': 'private, no-store' } });
}
