import 'dotenv/config';
import { z } from 'zod';

const envSchema = z.object({
  PORT: z.coerce.number().int().positive().default(3000),
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  DATABASE_URL: z
    .string()
    .min(1)
    .default('postgres://nashik:nashik_dev@localhost:5432/nashik_transit'),
  TRANSIT_ADAPTER: z.enum(['simulator', 'gtfs']).default('simulator'),
  PAYMENT_ADAPTER: z.enum(['simulator', 'razorpay']).default('simulator'),
  SMS_ADAPTER: z.enum(['simulator', 'gateway']).default('simulator'),
  JWT_SECRET: z
    .string()
    .min(16)
    .default('dev-only-change-in-production-32chars'),
  QR_SIGNING_PRIVATE_KEY: z.string().default(''),
  QR_SIGNING_PUBLIC_KEY: z.string().default(''),
  HELPLINE_NUMBER: z.string().default(''),
  GTFS_STATIC_URL: z.string().default(''),
  GTFS_RT_VEHICLE_POSITIONS_URL: z.string().default(''),
  RAZORPAY_KEY_ID: z.string().default(''),
  RAZORPAY_KEY_SECRET: z.string().default(''),
  RAZORPAY_WEBHOOK_SECRET: z.string().default(''),
});

export type Env = z.infer<typeof envSchema>;

export const env: Env = envSchema.parse(process.env);
