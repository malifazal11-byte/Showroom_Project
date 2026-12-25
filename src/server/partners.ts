import 'server-only';
import { BadRequestException, NotFoundException } from './http';
import { Db } from './db';
import type { TenantContext } from './context';
import { mapPgError } from './pg-errors';

export type PartnerDto = { name: string; phone: string; idCard: string; address: string };
export type InvestmentDto = { amountPkr: string; investedOn: string; note?: string };

export class PartnersService {
  constructor(private readonly db: Db) {}

  async list(ctx: TenantContext) {
    return this.db.asUser(ctx.userId, async (c) => {
      const { rows } = await c.query(
        `select id, name, phone, id_card as "idCard", address,
                created_at as "createdAt", updated_at as "updatedAt"
           from public.partners where tenant_id = $1 order by lower(name), id`,
        [ctx.tenant.id],
      );
      const investments = await c.query(
        `select id, partner_id as "partnerId", amount_pkr::text as "amountPkr",
                invested_on as "investedOn", note, created_at as "createdAt"
           from public.partner_investments
          where tenant_id = $1 order by invested_on desc, created_at desc`,
        [ctx.tenant.id],
      );
      const purchases = await c.query(
        `select partner_id as "partnerId", coalesce(sum(purchase_price_pkr), 0)::text as "spentPkr"
           from public.vehicles
          where tenant_id = $1 and partner_id is not null
          group by partner_id`,
        [ctx.tenant.id],
      );
      const ledger = await c.query(
        `select v.partner_id as "partnerId", v.id as "vehicleId",
                concat_ws(' ', v.model_year, v.make, v.model, v.variant) as "vehicleName",
                v.acquisition_date as "purchaseDate", v.purchase_price_pkr::text as "purchasePricePkr",
                s.id as "saleId", s.status as "saleStatus", s.sale_date as "saleDate",
                s.sale_price_pkr::text as "salePricePkr",
                coalesce((select sum(e.amount_pkr) from public.vehicle_expenses e where e.vehicle_id = v.id and e.voided_at is null), 0)::text as "expensesPkr",
                coalesce(v.broker_commission_pkr, 0)::text as "purchaseBrokerCommissionPkr",
                coalesce(s.broker_commission_pkr, 0)::text as "saleBrokerCommissionPkr"
           from public.vehicles v
           left join public.sales s on s.vehicle_id = v.id and s.status <> 'cancelled'
          where v.tenant_id = $1 and v.partner_id is not null
          order by v.acquisition_date desc nulls last, v.created_at desc`,
        [ctx.tenant.id],
      );
      const brokerPayments = await c.query(
        `select bp.partner_id as "partnerId", bp.id, bp.amount_pkr::text as "amountPkr", bp.paid_on as "paidOn", bp.note,
                b.name as "brokerName"
           from public.broker_payments bp join public.brokers b on b.id = bp.broker_id
          where bp.tenant_id = $1 and bp.partner_id is not null
          order by bp.paid_on desc, bp.created_at desc`,
        [ctx.tenant.id],
      );
      const spentByPartner = new Map<string, string>(purchases.rows.map((row) => [row.partnerId, row.spentPkr]));
      const ledgerByPartner = new Map<string, typeof ledger.rows>();
      for (const item of ledger.rows) {
        const current = ledgerByPartner.get(item.partnerId) ?? [];
        current.push(item);
        ledgerByPartner.set(item.partnerId, current);
      }
      const brokerPaymentsByPartner = new Map<string, typeof brokerPayments.rows>();
      for (const payment of brokerPayments.rows) {
        const current = brokerPaymentsByPartner.get(payment.partnerId) ?? [];
        current.push(payment);
        brokerPaymentsByPartner.set(payment.partnerId, current);
      }
      const byPartner = new Map<string, typeof investments.rows>();
      for (const investment of investments.rows) {
        const current = byPartner.get(investment.partnerId) ?? [];
        current.push(investment);
        byPartner.set(investment.partnerId, current);
      }
      return rows.map((partner) => {
        const partnerInvestments = byPartner.get(partner.id) ?? [];
        const partnerBrokerPayments = brokerPaymentsByPartner.get(partner.id) ?? [];
        return {
          ...partner,
          investments: partnerInvestments,
          totalInvestmentsPkr: partnerInvestments.reduce((sum, investment) => sum + Number(investment.amountPkr), 0).toFixed(2),
          totalPurchasesPkr: (spentByPartner.get(partner.id) ?? '0.00'),
          balancePkr: (partnerInvestments.reduce((sum, investment) => sum + Number(investment.amountPkr), 0) - Number(spentByPartner.get(partner.id) ?? 0) - partnerBrokerPayments.reduce((sum, payment) => sum + Number(payment.amountPkr), 0)).toFixed(2),
          brokerPayments: partnerBrokerPayments,
          transactions: (ledgerByPartner.get(partner.id) ?? []).map((item) => ({
            ...item,
            commissionsPkr: (Number(item.purchaseBrokerCommissionPkr) + Number(item.saleBrokerCommissionPkr)).toFixed(2),
            profitPkr: item.salePricePkr == null ? null : (Number(item.salePricePkr) - Number(item.purchasePricePkr ?? 0) - Number(item.expensesPkr) - Number(item.purchaseBrokerCommissionPkr) - Number(item.saleBrokerCommissionPkr)).toFixed(2),
          })),
        };
      });
    });
  }

  async create(ctx: TenantContext, dto: PartnerDto) {
    try {
      return await this.db.asUser(ctx.userId, async (c) => {
        const { rows } = await c.query(
          `insert into public.partners (tenant_id, name, phone, id_card, address)
           values ($1, $2, $3, $4, $5)
           returning id, name, phone, id_card as "idCard", address,
                     created_at as "createdAt", updated_at as "updatedAt"`,
          [ctx.tenant.id, dto.name.trim(), dto.phone.trim(), dto.idCard.trim(), dto.address.trim()],
        );
        return rows[0];
      });
    } catch (e) {
      if ((e as { code?: string }).code === '23505') throw new BadRequestException('A partner with this ID card is already saved.');
      mapPgError(e);
    }
  }

  async update(ctx: TenantContext, id: string, dto: PartnerDto) {
    try {
      return await this.db.asUser(ctx.userId, async (c) => {
        const { rows } = await c.query(
          `update public.partners set name = $3, phone = $4, id_card = $5, address = $6, updated_at = now()
            where tenant_id = $1 and id = $2
            returning id, name, phone, id_card as "idCard", address,
                      created_at as "createdAt", updated_at as "updatedAt"`,
          [ctx.tenant.id, id, dto.name.trim(), dto.phone.trim(), dto.idCard.trim(), dto.address.trim()],
        );
        if (!rows[0]) throw new NotFoundException('Partner not found');
        return rows[0];
      });
    } catch (e) {
      if ((e as { code?: string }).code === '23505') throw new BadRequestException('A partner with this ID card is already saved.');
      mapPgError(e);
    }
  }

  async addInvestment(ctx: TenantContext, partnerId: string, dto: InvestmentDto) {
    try {
      return await this.db.asUser(ctx.userId, async (c) => {
        const partner = await c.query('select id from public.partners where tenant_id = $1 and id = $2', [ctx.tenant.id, partnerId]);
        if (!partner.rows[0]) throw new NotFoundException('Partner not found');
        const { rows } = await c.query(
          `insert into public.partner_investments (tenant_id, partner_id, amount_pkr, invested_on, note)
           values ($1, $2, $3, $4, $5)
           returning id, partner_id as "partnerId", amount_pkr::text as "amountPkr",
                     invested_on as "investedOn", note, created_at as "createdAt"`,
          [ctx.tenant.id, partnerId, dto.amountPkr, dto.investedOn, dto.note?.trim() || null],
        );
        const total = await c.query(
          'select coalesce(sum(amount_pkr), 0)::text as "balancePkr" from public.partner_investments where tenant_id = $1 and partner_id = $2',
          [ctx.tenant.id, partnerId],
        );
        return { investment: rows[0], balancePkr: total.rows[0].balancePkr };
      });
    } catch (e) {
      mapPgError(e);
    }
  }
}
