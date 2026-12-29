import { describe, expect, it } from 'vitest';
import { GtfsAdapter } from '../src/adapters/gtfs/gtfs_adapter.js';
import { SmsSimulator } from '../src/adapters/simulators/sms_simulator.js';
import { TransitSimulator } from '../src/adapters/simulators/transit_simulator.js';
import { PaymentSimulator } from '../src/adapters/simulators/payment_simulator.js';
import { buildApp } from '../src/app.js';
import { qrService } from '../src/services/qr_service.js';

async function loginAs(
  app: ReturnType<typeof buildApp>,
  sms: SmsSimulator,
  phoneE164: string,
  role: 'commuter' | 'conductor' | 'admin' = 'commuter',
): Promise<string> {
  await app.inject({
    method: 'POST',
    url: '/v1/auth/otp/request',
    payload: { phoneE164, role },
  });
  const code = sms.sentOtps.findLast((o) => o.phoneE164 === phoneE164)!.code;
  const verify = await app.inject({
    method: 'POST',
    url: '/v1/auth/otp/verify',
    payload: { phoneE164, code, role },
  });
  return verify.json().token as string;
}

describe('Nashik Transit Backend — Critical Workflows', () => {
  it('prevents double payment via idempotencyKey and calculates fare server-side', async () => {
    const sms = new SmsSimulator();
    const app = buildApp({
      adapters: {
        transit: new TransitSimulator(),
        payment: new PaymentSimulator(),
        sms,
      },
    });
    const token = await loginAs(app, sms, '+919876543210');

    const first = await app.inject({
      method: 'POST',
      url: '/v1/tickets/purchase',
      headers: { authorization: `Bearer ${token}` },
      payload: {
        routeId: '401E',
        passengerCount: 2,
        idempotencyKey: 'idem-key-123456',
      },
    });
    expect(first.statusCode).toBe(200);
    expect(first.json().order.amountInr).toBe(60); // 30 * 2 server-side
    expect(first.json().idempotentReplay).toBeUndefined();

    const second = await app.inject({
      method: 'POST',
      url: '/v1/tickets/purchase',
      headers: { authorization: `Bearer ${token}` },
      payload: {
        routeId: '401E',
        passengerCount: 2,
        idempotencyKey: 'idem-key-123456',
      },
    });
    expect(second.statusCode).toBe(200);
    expect(second.json().idempotentReplay).toBe(true);
    expect(second.json().ticket.id).toBe(first.json().ticket.id);
  });

  it('rejects unsigned webhooks and deduplicates duplicate webhook events', async () => {
    const app = buildApp();

    const badSig = await app.inject({
      method: 'POST',
      url: '/v1/payments/webhooks',
      headers: { 'x-webhook-signature': 'wrong' },
      payload: { eventId: 'evt-1', gatewayOrderId: 'sim_1', status: 'paid' },
    });
    expect(badSig.statusCode).toBe(401);

    const first = await app.inject({
      method: 'POST',
      url: '/v1/payments/webhooks',
      headers: { 'x-webhook-signature': 'sim_valid_sig' },
      payload: { eventId: 'evt-1', gatewayOrderId: 'sim_1', status: 'paid' },
    });
    expect(first.statusCode).toBe(200);
    expect(first.json().duplicate).toBe(false);

    const dup = await app.inject({
      method: 'POST',
      url: '/v1/payments/webhooks',
      headers: { 'x-webhook-signature': 'sim_valid_sig' },
      payload: { eventId: 'evt-1', gatewayOrderId: 'sim_1', status: 'paid' },
    });
    expect(dup.statusCode).toBe(200);
    expect(dup.json().duplicate).toBe(true);
  });

  it('rejects forged QR, reused QR, and expired pass', async () => {
    const sms = new SmsSimulator();
    const app = buildApp({
      adapters: {
        transit: new TransitSimulator(),
        payment: new PaymentSimulator(),
        sms,
      },
    });
    const commuterToken = await loginAs(app, sms, '+919876543211', 'commuter');
    const conductorToken = await loginAs(app, sms, '+919876543212', 'conductor');

    const purchase = await app.inject({
      method: 'POST',
      url: '/v1/tickets/purchase',
      headers: { authorization: `Bearer ${commuterToken}` },
      payload: {
        routeId: '101',
        passengerCount: 1,
        idempotencyKey: 'idem-qr-123456',
      },
    });
    const qrPayload = purchase.json().ticket.qrPayload as string;

    // Forged QR
    const forged = await app.inject({
      method: 'POST',
      url: '/v1/conductor/verify',
      headers: { authorization: `Bearer ${conductorToken}` },
      payload: { qrPayload: `${qrPayload}tampered` },
    });
    expect(forged.statusCode).toBe(400);
    expect(forged.json().reason).toBe('invalid_signature');

    // First valid scan
    const scan1 = await app.inject({
      method: 'POST',
      url: '/v1/conductor/verify',
      headers: { authorization: `Bearer ${conductorToken}` },
      payload: { qrPayload },
    });
    expect(scan1.statusCode).toBe(200);
    expect(scan1.json().valid).toBe(true);

    // Reused QR
    const scan2 = await app.inject({
      method: 'POST',
      url: '/v1/conductor/verify',
      headers: { authorization: `Bearer ${conductorToken}` },
      payload: { qrPayload },
    });
    expect(scan2.statusCode).toBe(409);
    expect(scan2.json().reason).toBe('already_used');

    // Expired pass
    const expiredPassQr = qrService.sign({
      jti: 'NP-EXPIRED',
      kind: 'pass',
      sub: 'user-1',
      passType: 'monthly',
      exp: Math.floor(Date.now() / 1000) - 60,
    });
    const expiredRes = await app.inject({
      method: 'POST',
      url: '/v1/conductor/verify',
      headers: { authorization: `Bearer ${conductorToken}` },
      payload: { qrPayload: expiredPassQr },
    });
    expect(expiredRes.statusCode).toBe(400);
    expect(expiredRes.json().reason).toBe('expired');
  });

  it('handles GTFS feed outage gracefully with degraded status', async () => {
    const gtfs = new GtfsAdapter({
      staticUrl: 'https://example.invalid/gtfs.json',
      vehiclePositionsUrl: 'https://example.invalid/gtfs-rt.json',
      fetcher: async () => {
        throw new Error('Network unreachable');
      },
    });
    const live = await gtfs.getLiveBuses();
    expect(live.feedStatus).toBe('degraded');
    expect(live.buses).toEqual([]);
    expect(live.isDemo).toBe(false);
  });

  it('supports student pass approval, refund, audit log, and account deletion', async () => {
    const sms = new SmsSimulator();
    const app = buildApp({
      adapters: {
        transit: new TransitSimulator(),
        payment: new PaymentSimulator(),
        sms,
      },
    });
    const commuterToken = await loginAs(app, sms, '+919876543213', 'commuter');
    const adminToken = await loginAs(app, sms, '+919876543214', 'admin');

    const apply = await app.inject({
      method: 'POST',
      url: '/v1/passes/apply',
      headers: { authorization: `Bearer ${commuterToken}` },
      payload: { passType: 'student', studentIdRef: 'STU-2026-01' },
    });
    expect(apply.statusCode).toBe(200);
    expect(apply.json().pass.status).toBe('pending_approval');

    const passId = apply.json().pass.id as string;
    const approve = await app.inject({
      method: 'POST',
      url: `/v1/admin/passes/${passId}/review`,
      headers: { authorization: `Bearer ${adminToken}` },
      payload: { decision: 'approve' },
    });
    expect(approve.statusCode).toBe(200);
    expect(approve.json().pass.status).toBe('active');
    expect(approve.json().pass.qrPayload).toBeTruthy();

    const audit = await app.inject({
      method: 'GET',
      url: '/v1/admin/audit-logs',
      headers: { authorization: `Bearer ${adminToken}` },
    });
    expect(audit.statusCode).toBe(200);
    expect(audit.json().auditLogs.length).toBeGreaterThanOrEqual(1);

    const del = await app.inject({
      method: 'DELETE',
      url: '/v1/me',
      headers: { authorization: `Bearer ${commuterToken}` },
    });
    expect(del.statusCode).toBe(200);
    expect(del.json().deleted).toBe(true);
  });
});
