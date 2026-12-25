import type { Metadata } from 'next';
import { BrokerForm } from '@/components/admin/broker-forms';
import { AdminHeading, Panel } from '@/components/admin/parts';
import { getBrokers } from '@/lib/staff/brokers';
import { getPartners } from '@/lib/staff/partners';
import { can } from '@/lib/staff/roles';
import { requireStaff } from '@/lib/staff/session';
import { BrokersList } from './brokers-list';
export const metadata: Metadata = { title: 'Brokers' };
export default async function BrokersPage() {
  const { role } = await requireStaff();
  if (!can.viewTeam(role)) return <AdminHeading title="Brokers">Only the owner and general manager can manage brokers.</AdminHeading>;
  const [brokers, partners] = await Promise.all([getBrokers(), getPartners()]);
  return <><AdminHeading title="Brokers">Add brokers once, select them on purchases or sales, and keep their commission balance in one ledger.</AdminHeading><div className="grid items-start gap-5 xl:grid-cols-[1.5fr_1fr]"><Panel title="Saved brokers" note={`${brokers.length} ${brokers.length === 1 ? 'broker' : 'brokers'}`}><BrokersList brokers={brokers} partners={partners.map((p) => ({ id: p.id, name: p.name }))} /></Panel><Panel title="Add a broker"><BrokerForm /></Panel></div></>;
}
