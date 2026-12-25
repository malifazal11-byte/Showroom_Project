# GULF MOTORS Hostinger migration

This folder contains the migration plan and repeatable backup/verification helpers. It does not contain credentials or production secrets.

## Current audit

- Framework: Next.js 16.5.1, React 19.3.1, TypeScript 5.
- Runtime: Node.js; package manager: npm (`package-lock.json`).
- Start command: `npm start`; build command: `npm run build`.
- Data access: direct PostgreSQL through `pg` in `src/server/db.ts`.
- Authentication: Supabase Auth plus application membership/role checks.
- Authorization: PostgreSQL RLS policies and server-side role checks.
- Files: Supabase Storage buckets `vehicle-media` and `vehicle-documents`.
- Scheduled work: Vercel cron for `/api/cron/publishing`.
- Git source currently configured locally: `Hamzashoukat003/Showroom_Project.git`, branch `main`; Hostinger staging is connected to the fork `malifazal11-byte/Showroom_Project`, branch `main`.

## Safe migration order

1. Create a new Hostinger Node.js Web App on a temporary domain.
2. Create a dedicated MariaDB database and user for this app only.
3. Take a fresh Supabase snapshot and verify its table counts/checksums.
4. Port the PostgreSQL schema and business rules to MariaDB 10.6+/MySQL 8-compatible SQL.
5. Add a MariaDB data-access adapter and run the application test suite against a restored copy.
6. Migrate authentication and storage with an explicit compatibility strategy.
7. Restore data and verify table counts, relationships, financial totals and login/CRUD flows.
8. Run Hostinger staging on the temporary domain while Vercel remains the production system.
9. Freeze writes, run a final delta sync, verify again, and switch traffic only after explicit approval.

## Current migration state

- Hostinger temporary Node.js Web App has been created and connected to the fork.
- A dedicated Hostinger MySQL database/user has been created and its `DATABASE_URL` was attached by hPanel.
- `mysql2` is now declared in `package.json`.
- `generate-mariadb-schema.mjs` creates a MariaDB-compatible schema from the verified metadata snapshot; the generated schema is `mariadb-schema.sql`.
- The application query layer is still PostgreSQL-specific. Do not tick Hostinger's generic `db.js` confirmation or switch production traffic until service queries, auth and storage have been ported and tested.

## Important incompatibilities to resolve before cutover

- PostgreSQL-specific SQL is used throughout `src/server`: `$n` parameters, `ILIKE`, casts, `jsonb`, `uuid`, `RETURNING`, window/count expressions and PostgreSQL functions.
- Supabase Auth tables/functions and RLS cannot be copied into MariaDB. A MariaDB-compatible authentication strategy must be chosen and tested; passwords must not be exported in plaintext.
- Supabase Storage paths and signed URLs need a Hostinger storage adapter or a separately retained storage service.
- PostgreSQL triggers/functions implement inventory limits, audit history, sale effects, payment rules and role enforcement. These must be reimplemented as application transactions and/or MariaDB triggers.
- Vercel cron must be replaced with Hostinger's scheduler/cron or an external scheduler.

## Backup

The current secure snapshot is outside the repository at:

`D:\My Projects\Showroom_Project\secure\supabase-backup-2026-12-25.json`

It contains schema metadata and data, so it must remain outside Git and outside any public deployment artifact.
