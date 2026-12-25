import type { Metadata } from "next";
import { PartnerForm } from "@/components/admin/partner-forms";
import { AdminHeading, Panel } from "@/components/admin/parts";
import { can } from "@/lib/staff/roles";
import { getPartners } from "@/lib/staff/partners";
import { requireStaff } from "@/lib/staff/session";
import { PartnersList } from "./partners-list";

export const metadata: Metadata = { title: "Heads and partners" };

export default async function PartnersPage() {
  const { role } = await requireStaff();
  if (!can.viewTeam(role)) return <AdminHeading title="Heads / partners">Only the owner and general manager can manage showroom partners.</AdminHeading>;
  const partners = await getPartners();
  return (
    <>
      <AdminHeading title="Heads / partners">Save the showroom heads and partners who are connected with the business. Only the owner and general manager can edit these records.</AdminHeading>
      <div className="grid items-start gap-5 xl:grid-cols-[1.5fr_1fr]">
        <Panel title="Saved heads and partners" note={`${partners.length} ${partners.length === 1 ? "partner" : "partners"}`}>
          <PartnersList partners={partners} />
        </Panel>
        <Panel title="Add a head / partner">
          <PartnerForm />
        </Panel>
      </div>
    </>
  );
}

