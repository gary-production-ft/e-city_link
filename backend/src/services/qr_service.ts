import crypto from 'node:crypto';
import { env } from '../config/env.js';

export interface QrClaims {
  jti: string;
  kind: 'ticket' | 'pass';
  sub: string;
  routeId?: string;
  passType?: 'daily' | 'monthly' | 'student';
  passengers?: number;
  exp: number;
}

class QrService {
  private readonly privateKey: crypto.KeyObject;
  public readonly publicKey: crypto.KeyObject;

  constructor() {
    if (env.QR_SIGNING_PRIVATE_KEY && env.QR_SIGNING_PUBLIC_KEY) {
      this.privateKey = crypto.createPrivateKey(env.QR_SIGNING_PRIVATE_KEY);
      this.publicKey = crypto.createPublicKey(env.QR_SIGNING_PUBLIC_KEY);
    } else {
      const pair = crypto.generateKeyPairSync('ed25519');
      this.privateKey = pair.privateKey;
      this.publicKey = pair.publicKey;
    }
  }

  sign(claims: QrClaims): string {
    const payload = Buffer.from(JSON.stringify(claims)).toString('base64url');
    const sig = crypto
      .sign(null, Buffer.from(payload), this.privateKey)
      .toString('base64url');
    return `${payload}.${sig}`;
  }

  verifyOffline(token: string, nowSeconds = Math.floor(Date.now() / 1000)): {
    valid: boolean;
    reason?: 'malformed' | 'invalid_signature' | 'expired';
    claims?: QrClaims;
  } {
    const parts = token.split('.');
    if (parts.length !== 2) return { valid: false, reason: 'malformed' };
    const [payload, sig] = parts;
    let ok = false;
    try {
      ok = crypto.verify(
        null,
        Buffer.from(payload),
        this.publicKey,
        Buffer.from(sig, 'base64url'),
      );
    } catch {
      return { valid: false, reason: 'invalid_signature' };
    }
    if (!ok) return { valid: false, reason: 'invalid_signature' };
    const claims = JSON.parse(
      Buffer.from(payload, 'base64url').toString('utf8'),
    ) as QrClaims;
    if (claims.exp < nowSeconds) {
      return { valid: false, reason: 'expired', claims };
    }
    return { valid: true, claims };
  }
}

export const qrService = new QrService();
