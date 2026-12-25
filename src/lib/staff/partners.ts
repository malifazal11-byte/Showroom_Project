import 'server-only';
import { callAs, requireStaff } from './session';

export type Partner = {
  id: string;
  name: string;
  phone: string;
  idCard: string;
  address: string;
  createdAt: string;
  updatedAt: string;
  balancePkr: string;
  totalInvestmentsPkr: string;
  totalPurchasesPkr: string;
  investments: PartnerInvestment[];
  transactions: PartnerTransaction[];
  brokerPayments: PartnerBrokerPayment[];
};

export type PartnerBrokerPayment = { id: string; amountPkr: string; paidOn: string; note: string | null; brokerName: string };

export type PartnerTransaction = {
  partnerId: string;
  vehicleId: string;
  vehicleName: string;
  purchaseDate: string | null;
  purchasePricePkr: string | null;
  saleId: string | null;
  saleStatus: string | null;
  saleDate: string | null;
  salePricePkr: string | null;
  expensesPkr: string;
  commissionsPkr: string;
  purchaseBrokerCommissionPkr: string;
  saleBrokerCommissionPkr: string;
  profitPkr: string | null;
};

export type PartnerInvestment = {
  id: string;
  partnerId: string;
  amountPkr: string;
  investedOn: string;
  note: string | null;
  createdAt: string;
};

export async function getPartners() {
  const { access } = await requireStaff();
  return callAs<Partner[]>(access, '/partners');
}
