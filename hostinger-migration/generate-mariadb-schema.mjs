#!/usr/bin/env node
import fs from "node:fs";

const input = process.argv[2];
const output = process.argv[3] ?? "hostinger-migration/mariadb-schema.sql";
if (!input) {
  console.error("Usage: node hostinger-migration/generate-mariadb-schema.mjs <backup.json> [schema.sql]");
  process.exit(2);
}

const snapshot = JSON.parse(fs.readFileSync(input, "utf8"));
const metadata = snapshot.metadata;
const q = (name) => `\`${String(name).replaceAll("`", "``")}\``;

function typeOf(column) {
  const type = column.udt_name ?? column.data_type;
  if (type === "uuid") return "CHAR(36)";
  if (type === "int8") return "BIGINT";
  if (type === "int4") return "INT";
  if (type === "int2") return "SMALLINT";
  if (type === "numeric") return "DECIMAL(24, 2)";
  if (type === "jsonb" || type === "json") return "JSON";
  if (type === "bool") return "TINYINT(1)";
  if (type === "date") return "DATE";
  if (type === "timestamp with time zone" || type === "timestamptz") return "DATETIME(3)";
  if (type === "timestamp without time zone" || type === "timestamp") return "DATETIME(3)";
  if (type === "float8") return "DOUBLE";
  if (type === "float4") return "FLOAT";
  if (type === "bytea") return "LONGBLOB";
  return "TEXT";
}

function defaultOf(value) {
  if (value == null) return "";
  const raw = String(value).trim();
  if (/^now\(\)/i.test(raw) || /^CURRENT_TIMESTAMP/i.test(raw)) return " DEFAULT CURRENT_TIMESTAMP(3)";
  if (/^CURRENT_DATE/i.test(raw)) return " DEFAULT (CURRENT_DATE)";
  if (/^'[^']*'::/i.test(raw)) return ` DEFAULT ${raw.replace(/::[a-z_]+$/i, "")}`;
  if (/^gen_random_uuid\(\)/i.test(raw)) return "";
  if (/^nextval\(/i.test(raw)) return "";
  if (/^(true|false)$/i.test(raw)) return ` DEFAULT ${raw.toLowerCase() === "true" ? 1 : 0}`;
  return ` DEFAULT ${raw}`;
}

const columns = new Map();
for (const column of metadata.columns) {
  if (!columns.has(column.table_name)) columns.set(column.table_name, []);
  columns.get(column.table_name).push(column);
}
for (const list of columns.values()) list.sort((a, b) => a.ordinal_position - b.ordinal_position);

const constraints = metadata.constraints ?? [];
const primary = new Map();
const foreignKeys = [];
for (const c of constraints) {
  if (c.constraint_type === "PRIMARY KEY" && c.column_name) {
    if (!primary.has(c.table_name)) primary.set(c.table_name, []);
    primary.get(c.table_name).push(c.column_name);
  }
  if (c.constraint_type === "FOREIGN KEY" && c.column_name && c.referenced_table && c.referenced_column) foreignKeys.push(c);
}

const out = ["-- Generated from a verified PostgreSQL metadata snapshot.", "-- No production rows or secrets are included.", "SET NAMES utf8mb4;", "SET FOREIGN_KEY_CHECKS=0;", ""];
for (const table of metadata.tables) {
  const defs = (columns.get(table) ?? []).map((column) => {
    const nullable = column.is_nullable === "YES" ? " NULL" : " NOT NULL";
    return `  ${q(column.column_name)} ${typeOf(column)}${nullable}${defaultOf(column.column_default)}`;
  });
  const pk = primary.get(table) ?? [];
  if (pk.length) defs.push(`  PRIMARY KEY (${pk.map(q).join(", ")})`);
  for (const fk of foreignKeys.filter((item) => item.table_name === table)) {
    defs.push(`  CONSTRAINT ${q(fk.constraint_name)} FOREIGN KEY (${q(fk.column_name)}) REFERENCES ${q(fk.referenced_table)} (${q(fk.referenced_column)})`);
  }
  out.push(`CREATE TABLE IF NOT EXISTS ${q(table)} (\n${defs.join(",\n")}\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`, "");
}

for (const index of metadata.indexes ?? []) {
  if (index.indexname.endsWith("_pkey")) continue;
  const match = String(index.indexdef).match(/CREATE (UNIQUE )?INDEX .* ON .*?\((.*)\)/i);
  if (!match) continue;
  const columnsPart = match[2].replace(/\s+DESC\b/gi, "").replace(/\s+ASC\b/gi, "").trim();
  if (!columnsPart || /WHERE/i.test(columnsPart)) continue;
  out.push(`CREATE ${match[1] ?? ""}INDEX IF NOT EXISTS ${q(index.indexname)} ON ${q(index.tablename)} (${columnsPart});`);
}
out.push("SET FOREIGN_KEY_CHECKS=1;", "");
fs.writeFileSync(output, out.join("\n"));
console.log(`Wrote ${output} for ${metadata.tables.length} tables.`);
