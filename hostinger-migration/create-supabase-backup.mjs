import fs from "node:fs/promises";
import path from "node:path";
import pg from "pg";

const { Client } = pg;

async function main() {
  const output = process.argv[2];
  if (!output) throw new Error("Usage: node --env-file=.env.local create-supabase-backup.mjs <output.json>");

  const client = new Client({ connectionString: process.env.DATABASE_URL });
  await client.connect();
  try {
    const schema = "public";
    const tables = (await client.query("select table_name from information_schema.tables where table_schema = $1 and table_type = 'BASE TABLE' order by table_name", [schema])).rows.map((r) => r.table_name);
    const metadata = {
      columns: (await client.query("select table_name, column_name, ordinal_position, data_type, udt_name, is_nullable, column_default from information_schema.columns where table_schema = $1 order by table_name, ordinal_position", [schema])).rows,
      constraints: (await client.query("select tc.table_name, tc.constraint_name, tc.constraint_type, kcu.column_name, ccu.table_name as referenced_table, ccu.column_name as referenced_column from information_schema.table_constraints tc left join information_schema.key_column_usage kcu on tc.constraint_name = kcu.constraint_name and tc.table_schema = kcu.table_schema left join information_schema.constraint_column_usage ccu on ccu.constraint_name = tc.constraint_name and ccu.table_schema = tc.table_schema where tc.table_schema = $1 order by tc.table_name, tc.constraint_name, kcu.ordinal_position", [schema])).rows,
      indexes: (await client.query("select tablename, indexname, indexdef from pg_indexes where schemaname = $1 order by tablename, indexname", [schema])).rows,
      routines: (await client.query("select routine_name, routine_type, data_type, routine_definition from information_schema.routines where routine_schema = $1 order by routine_name", [schema])).rows,
      triggers: (await client.query("select event_object_table, trigger_name, event_manipulation, action_statement from information_schema.triggers where trigger_schema = $1 order by event_object_table, trigger_name", [schema])).rows,
      policies: (await client.query("select schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check from pg_policies where schemaname = $1 order by tablename, policyname", [schema])).rows,
    };
    const data = {};
    const counts = {};
    for (const table of tables) {
      const rows = (await client.query(`select * from public.${table}`)).rows;
      data[table] = rows;
      counts[table] = rows.length;
    }
    await fs.mkdir(path.dirname(output), { recursive: true });
    await fs.writeFile(output, JSON.stringify({ generatedAt: new Date().toISOString(), source: "Supabase PostgreSQL", schema, counts, metadata: { tables, ...metadata }, data }, null, 2));
    console.log(JSON.stringify({ output, tableCount: tables.length, counts }, null, 2));
  } finally {
    await client.end();
  }
}

main().catch((error) => { console.error("BACKUP_FAILED:", error.message); process.exit(1); });
