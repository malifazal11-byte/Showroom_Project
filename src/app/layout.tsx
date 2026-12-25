import type { Metadata, Viewport } from "next";
import { getSite, siteUrl, usingSampleData } from "@/lib/site";
import "./globals.css";

export async function generateMetadata(): Promise<Metadata> {
  const site = await getSite();
  return {
    metadataBase: new URL(siteUrl),
    title: { default: site.seoTitle ?? `${site.name} | Cars for sale in Pakistan`, template: `%s | ${site.name}` },
    description: site.description,
    openGraph: { siteName: site.name, type: "website", locale: "en_PK" },
    // Sample cars must never turn up in search results.
    ...(usingSampleData && { robots: { index: false, follow: false } }),
  };
}

export const viewport: Viewport = { themeColor: "#101820" };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className="antialiased">
      <body className="flex min-h-dvh flex-col">{children}</body>
    </html>
  );
}
