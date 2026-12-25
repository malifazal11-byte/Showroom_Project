import 'server-only';
import { BadRequestException, NotFoundException } from './http';
import { Db } from './db';
import type { TenantContext } from './context';
import { mapPgError } from './pg-errors';

export type BrokerDto = { name: string; phone: string; idCard: string; address: string };
export type BrokerPaymentDto = { amountPkr: string; paidOn: string; note?: string; partnerId?: string };

export class BrokersService {
  constructor(private readonly db: Db) {}

  async list(ctx: TenantContext) {
    return this.db.asUser(ctx.userId, async (c) => {
      const { rows } = await c.query(`select id, name, phone, id_card as "idCard", address, created_at as "createdAt", updated_at as "updatedAt" from public.brokers where tenant_id = $1 order by lower(name), id`, [ctx.tenant.id]);
      const commissions = await c.query(
        `select broker_id as "brokerId", 'purchase' as source, id as source_id, make || ' ' || model as description,
                acquisition_date as event_date, broker_commission_pkr::text as amount_pkr
           from public.vehicles where tenant_id = $1 and broker_id is not null and broker_commission_pkr > 0
         union all
         select broker_id as "brokerId", 'sale' as source, id as source_id, 'Sale commission' as description,
                sale_date as event_date, broker_commission_pkr::text as amount_pkr
           from public.sales where tenant_id = $1 and status <> 'cancelled' and broker_id is not null and broker_commission_pkr > 0
         order by event_date desc`, [ctx.tenant.id]);
      const payments = await c.query(`select broker_id as "brokerId", partner_id as "partnerId", id, amount_pkr::text as "amountPkr", paid_on as "paidOn", note, created_at as "createdAt" from public.broker_payments where tenant_id = $1 order by paid_on desc, created_at desc`, [ctx.tenant.id]);
      return rows.map((broker) => {
        const earned = commissions.rows.filter((r) => r.brokerId === broker.id);
        const paid = payments.rows.filter((r) => r.brokerId === broker.id);
        const earnedTotal = earned.reduce((n, r) => n + Number(r.amount_pkr), 0);
        const paidTotal = paid.reduce((n, r) => n + Number(r.amountPkr), 0);
        return { ...broker, totalCommissionPkr: earnedTotal.toFixed(2), totalPaidPkr: paidTotal.toFixed(2), balancePkr: (earnedTotal - paidTotal).toFixed(2), commissions: earned.map((r) => ({ source: r.source, sourceId: r.source_id, description: r.description, eventDate: r.event_date, amountPkr: r.amount_pkr })), payments: paid };
      });
    });
  }

  async create(ctx: TenantContext, dto: BrokerDto) {
    try {
      return await this.db.asUser(ctx.userId, async (c) => {
        const { rows } = await c.query(`insert into public.brokers (tenant_id, name, phone, id_card, address) values ($1, $2, $3, $4, $5) returning id, name, phone, id_card as "idCard", address`, [ctx.tenant.id, dto.name.trim(), dto.phone.trim(), dto.idCard.trim(), dto.address.trim()]);
        return rows[0];
      });
    } catch (e) {
      if ((e as { code?: string }).code === '23505') throw new BadRequestException('A broker with this ID card is already saved.');
      mapPgError(e);
    }
  }

  async update(ctx: TenantContext, id: string, dto: BrokerDto) {
    try {
      return await this.db.asUser(ctx.userId, async (c) => {
        const { rows } = await c.query(`update public.brokers set name=$3, phone=$4, id_card=$5, address=$6, updated_at=now() where tenant_id=$1 and id=$2 returning id, name, phone, id_card as "idCard", address`, [ctx.tenant.id, id, dto.name.trim(), dto.phone.trim(), dto.idCard.trim(), dto.address.trim()]);
        if (!rows[0]) throw new NotFoundException('Broker not found');
        return rows[0];
      });
    } catch (e) {
      if ((e as { code?: string }).code === '23505') throw new BadRequestException('A broker with this ID card is already saved.');
      mapPgError(e);
    }
  }

  async pay(ctx: TenantContext, brokerId: string, dto: BrokerPaymentDto) {
    return this.db.asUser(ctx.userId, async (c) => {
      const broker = await c.query('select id from public.brokers where tenant_id=$1 and id=$2', [ctx.tenant.id, brokerId]);
      if (!broker.rows[0]) throw new NotFoundException('Broker not found');
      if (dto.partnerId) {
        const partner = await c.query('select id from public.partners where tenant_id=$1 and id=$2', [ctx.tenant.id, dto.partnerId]);
        if (!partner.rows[0]) throw new BadRequestException('The selected partner was not found');
      }
      const earned = await c.query(`select coalesce((select sum(broker_commission_pkr) from public.vehicles where tenant_id=$1 and broker_id=$2),0)+coalesce((select sum(broker_commission_pkr) from public.sales where tenant_id=$1 and status <> 'cancelled' and broker_id=$2),0) as total`, [ctx.tenant.id, brokerId]);
      const paid = await c.query('select coalesce(sum(amount_pkr),0) as total from public.broker_payments where tenant_id=$1 and broker_id=$2', [ctx.tenant.id, brokerId]);
      const balance = Number(earned.rows[0].total) - Number(paid.rows[0].total);
      if (Number(dto.amountPkr) > balance) throw new BadRequestException(`Broker payable balance is PKR ${balance.toLocaleString('en-PK')}`);
      const { rows } = await c.query(`insert into public.broker_payments (tenant_id, broker_id, partner_id, amount_pkr, paid_on, note) values ($1,$2,$3,$4,$5,$6) returning id`, [ctx.tenant.id, brokerId, dto.partnerId ?? null, dto.amountPkr, dto.paidOn, dto.note?.trim() || null]);
      return rows[0];
    });
  }
}
