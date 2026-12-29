import crypto from 'node:crypto';
import { env } from '../config/env.js';

export type UserRole = 'commuter' | 'conductor' | 'admin' | 'super_admin';

export interface AuthUser {
  id: string;
  phoneE164: string;
  role: UserRole;
  deletedAt: string | null;
}

export interface JwtPayload {
  sub: string;
  phone: string;
  role: UserRole;
  exp: number;
}

export function signJwt(user: AuthUser, ttlSeconds = 3600): string {
  const header = Buffer.from(
    JSON.stringify({ alg: 'HS256', typ: 'JWT' }),
  ).toString('base64url');
  const payload = Buffer.from(
    JSON.stringify({
      sub: user.id,
      phone: user.phoneE164,
      role: user.role,
      exp: Math.floor(Date.now() / 1000) + ttlSeconds,
    } satisfies JwtPayload),
  ).toString('base64url');
  const sig = crypto
    .createHmac('sha256', env.JWT_SECRET)
    .update(`${header}.${payload}`)
    .digest('base64url');
  return `${header}.${payload}.${sig}`;
}

export function verifyJwt(token: string): JwtPayload | null {
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  const [header, payload, sig] = parts;
  const expected = crypto
    .createHmac('sha256', env.JWT_SECRET)
    .update(`${header}.${payload}`)
    .digest('base64url');
  if (sig.length !== expected.length) return null;
  if (!crypto.timingSafeEqual(Buffer.from(sig), Buffer.from(expected))) {
    return null;
  }
  const decoded = JSON.parse(
    Buffer.from(payload, 'base64url').toString('utf8'),
  ) as JwtPayload;
  if (decoded.exp < Math.floor(Date.now() / 1000)) return null;
  return decoded;
}
