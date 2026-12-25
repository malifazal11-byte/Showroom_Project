import 'server-only';
import { callAs, requireStaff } from './session';

export type BrokerCommission = { source: 'purchase' | 'sale'; sourceId: string; description: string; eventDate: string | null; amountPkr: string };
export type BrokerPayment = { id: string; partnerId: string | null; amountPkr: string; paidOn: string; note: string | null; createdAt: string };
export type Broker = { id: string; name: string; phone: string; idCard: string; address: string; createdAt: string; updatedAt: string; totalCommissionPkr: string; totalPaidPkr: string; balancePkr: string; commissions: BrokerCommission[]; payments: BrokerPayment[] };

export async function getBrokers() {
  const { access } = await requireStaff();
  return callAs<Broker[]>(access, '/brokers');
}
