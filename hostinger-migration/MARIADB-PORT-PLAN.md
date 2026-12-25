# PostgreSQL to MariaDB port plan

## Database layer

Add `mysql2` as a server-only dependency and introduce a small typed pool/transaction wrapper. Keep the existing service interfaces so pages and actions do not change while queries are ported service by service.

## Required query conversions

| PostgreSQL | MariaDB approach |
|---|---|
| `$1, $2` parameters | `?` parameters in `mysql2` |
| `ILIKE` | `LOWER(column) LIKE LOWER(?)` |
| `::text`, `::uuid`, `::date` | explicit application conversion or `CAST(... AS CHAR/DATE)` |
| `jsonb` | `JSON` |
| `uuid` | `CHAR(36)` with application UUID generation |
| `RETURNING` | insert then `insertId`, or select by generated UUID |
| `timestamptz` | UTC `DATETIME(3)` plus explicit timezone handling |
| `ON CONFLICT` | `ON DUPLICATE KEY UPDATE` |
| `ANY(uuid[])` | temporary values table or `IN` placeholders |
| PostgreSQL functions/triggers | application transactions and MariaDB triggers |

## Authentication

Do not copy password hashes from Supabase Auth by guessing their format. The safe options are:

1. Keep Supabase Auth while moving business data to MariaDB, or
2. Create a new Hostinger auth store and require one-time password reset for every user, preserving user UUIDs and memberships.

The choice must be tested before production cutover.

## Verification gates

- Every source table has a destination count and checksum.
- Every foreign-key relationship has an orphan check.
- Partner/broker balances and sale/payment totals match source values.
- Staff login, role restrictions, inventory CRUD, uploads, sales, receipts, invoices, reports and exports pass on the temporary domain.
- Vercel remains untouched until the owner explicitly approves the final traffic switch.
