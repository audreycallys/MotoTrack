import { Pool } from "pg";
import { drizzle } from "drizzle-orm/node-postgres";
import * as schema from "./schema";
import dotenv from "dotenv";

dotenv.config();

const databaseUrl = process.env.DATABASE_URL;
const caCertificate = process.env.AIVEN_CA_CERT?.replace(/\\n/g, "\n");

if (!databaseUrl) {
  throw new Error("DATABASE_URL is not configured");
}

const url = new URL(databaseUrl);

if (caCertificate) {
  url.searchParams.delete("sslmode");
  url.searchParams.delete("sslrootcert");
}

const pool = new Pool({
  connectionString: url.toString(),
  ...(caCertificate
    ? {
        ssl: {
          ca: caCertificate,
          rejectUnauthorized: true,
        },
      }
    : {}),
});

export const db = drizzle(pool, { schema });
