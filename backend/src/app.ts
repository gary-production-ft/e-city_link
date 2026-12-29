import crypto from 'node:crypto';
import Fastify, { type FastifyInstance, type FastifyReply, type FastifyRequest } from 'fastify';
import { z } from 'zod';
import { createAdapters, type AdapterRegistry } from './adapters/registry.js';
import { env } from './config/env.js';
import { signJwt, verifyJwt, type AuthUser, type UserRole } from './services/auth_service.js';
import { handleAssistantChat } from './services/assistant_service.js';
import { qrService } from './services/qr_service.js';

export interface AppDependencies {
  adapters?: AdapterRegistry;
}

const PASS_FARES_INR: Record<'daily' | 'monthly' | 'student', number> = {
  daily: 60,
  monthly: 900,
  student: 450,
};

export function buildApp(deps: AppDependencies = {}): FastifyInstance {
  const app = Fastify({ logger: env.NODE_ENV !== 'test' });
  const adapters = deps.adapters ?? createAdapters();

  // Security headers & simple per-IP rate limiter (OWASP ASVS)
  const rateCounts = new Map<string, { count: number; resetAt: number }>();
  app.addHook('onRequest', async (req, reply) => {
    reply.header('X-Content-Type-Options', 'nosniff');
    reply.header('X-Frame-Options', 'DENY');
    reply.header('Referrer-Policy', 'no-referrer');

    const ip = req.ip || 'unknown';
    const now = Date.now();
    const entry = rateCounts.get(ip);
    if (!entry || entry.resetAt < now) {
      rateCounts.set(ip, { count: 1, resetAt: now + 60_000 });
    } else {
      entry.count++;
      if (entry.count > 120) {
        return reply.code(429).send({ error: 'Too many requests' });
      }
    }
  });

  // In-memory store for simulator/test mode (mirrors 001_init.sql tables)
  const users = new Map<string, AuthUser>();
  const otps = new Map<string, { code: string; expiresAt: number }>();
  const orders = new Map<
    string,
    {
      id: string;
      userId: string;
      idempotencyKey: string;
      gatewayOrderId: string;
      gatewayPaymentId?: string;
      amountInr: number;
      status: 'created' | 'pending' | 'paid' | 'failed' | 'refunded';
      purpose: 'ticket' | 'pass';
    }
  >();
  const ordersByIdempotency = new Map<string, string>();
  const webhookEvents = new Set<string>();
  const tickets = new Map<
    string,
    {
      id: string;
      userId: string;
      orderId: string;
      routeId: string;
      farePerPassengerInr: number;
      passengerCount: number;
      purchasedAt: string;
      validUntil: string;
      status: 'active' | 'used' | 'expired';
      qrPayload: string;
    }
  >();
  const passes = new Map<
    string,
    {
      id: string;
      userId: string;
      passType: 'daily' | 'monthly' | 'student';
      status: 'pending_approval' | 'approved' | 'rejected' | 'active' | 'expired';
      studentIdRef?: string;
      validUntil?: string;
      qrPayload?: string;
    }
  >();
  const redeemedQrs = new Set<string>();
  const alerts: Array<{
    id: string;
    title: string;
    description: string;
    severity: 'info' | 'warning' | 'error' | 'success';
    affectedRouteIds: string[];
    updatedLabel: string;
  }> = [];
  const complaints = new Map<
    string,
    { id: string; userId: string; category: string; description: string; status: string }
  >();
  const auditLogs: Array<{
    id: string;
    actorId: string;
    actorRole: UserRole;
    action: string;
    entityType: string;
    entityId: string;
    createdAt: string;
  }> = [];

  function requireAuth(roles?: UserRole[]) {
    return async (req: FastifyRequest, reply: FastifyReply) => {
      const auth = req.headers.authorization;
      if (!auth?.startsWith('Bearer ')) {
        return reply.code(401).send({ error: 'Unauthorized' });
      }
      const payload = verifyJwt(auth.slice(7));
      if (!payload) return reply.code(401).send({ error: 'Invalid token' });
      const user = users.get(payload.sub);
      if (!user || user.deletedAt) {
        return reply.code(401).send({ error: 'Account deleted or not found' });
      }
      if (roles && !roles.includes(user.role)) {
        return reply.code(403).send({ error: 'Forbidden' });
      }
      (req as FastifyRequest & { user: AuthUser }).user = user;
    };
  }

  function recordAudit(
    actor: AuthUser,
    action: string,
    entityType: string,
    entityId: string,
  ) {
    auditLogs.push({
      id: crypto.randomUUID(),
      actorId: actor.id,
      actorRole: actor.role,
      action,
      entityType,
      entityId,
      createdAt: new Date().toISOString(),
    });
  }

  app.get('/health', async () => ({
    status: 'ok',
    adapters: {
      transit: env.TRANSIT_ADAPTER,
      payment: env.PAYMENT_ADAPTER,
      sms: env.SMS_ADAPTER,
    },
    isDemo: adapters.transit.isDemo,
  }));

  app.get('/v1/config', async () => ({
    cityId: 'nashik',
    helplineNumber: env.HELPLINE_NUMBER || null,
    isDemo: adapters.transit.isDemo,
  }));

  // --- Transit ---
  app.get('/v1/routes', async (req) => {
    const q = (req.query as { q?: string; electric?: string }).q;
    const electricRaw = (req.query as { electric?: string }).electric;
    const electric =
      electricRaw === 'true' ? true : electricRaw === 'false' ? false : undefined;
    return adapters.transit.getRoutes({ q, electric });
  });

  app.get('/v1/routes/:routeId', async (req, reply) => {
    const { routeId } = req.params as { routeId: string };
    const route = await adapters.transit.getRouteById(routeId);
    if (!route) return reply.code(404).send({ error: 'Route not found' });
    return { route, isDemo: adapters.transit.isDemo };
  });

  app.get('/v1/stops', async (req) => {
    const { q } = req.query as { q?: string };
    return adapters.transit.getStops({ q });
  });

  app.get('/v1/stops/:stopId/arrivals', async (req) => {
    const { stopId } = req.params as { stopId: string };
    return adapters.transit.getStopArrivals(stopId);
  });

  app.get('/v1/live/buses', async (req) => {
    const { routeId } = req.query as { routeId?: string };
    return adapters.transit.getLiveBuses(routeId);
  });

  app.get('/v1/alerts', async () => ({
    alerts,
    isDemo: adapters.transit.isDemo,
  }));

  app.post('/v1/assistant/chat', async (req, reply) => {
    const body = z
      .object({
        message: z.string().min(1).max(500),
        language: z.enum(['en', 'mr', 'hi']).default('en'),
      })
      .safeParse(req.body);
    if (!body.success) return reply.code(400).send({ error: 'Invalid message' });
    return handleAssistantChat(adapters.transit, body.data);
  });

  // --- Auth (M4) ---
  app.post('/v1/auth/otp/request', async (req, reply) => {
    const body = z
      .object({
        phoneE164: z.string().regex(/^\+[1-9]\d{7,14}$/),
        role: z.enum(['commuter', 'conductor', 'admin']).optional(),
      })
      .safeParse(req.body);
    if (!body.success) return reply.code(400).send({ error: 'Invalid phone' });

    const code = String(crypto.randomInt(100000, 999999));
    otps.set(body.data.phoneE164, {
      code,
      expiresAt: Date.now() + 5 * 60 * 1000,
    });
    await adapters.sms.sendOtp(body.data.phoneE164, code);
    return { sent: true, isDemo: adapters.sms.isDemo };
  });

  app.post('/v1/auth/otp/verify', async (req, reply) => {
    const body = z
      .object({
        phoneE164: z.string(),
        code: z.string().length(6),
        role: z.enum(['commuter', 'conductor', 'admin']).optional(),
      })
      .safeParse(req.body);
    if (!body.success) return reply.code(400).send({ error: 'Invalid input' });

    const challenge = otps.get(body.data.phoneE164);
    if (!challenge || challenge.expiresAt < Date.now() || challenge.code !== body.data.code) {
      return reply.code(401).send({ error: 'Invalid or expired OTP' });
    }
    otps.delete(body.data.phoneE164);

    let user = Array.from(users.values()).find(
      (u) => u.phoneE164 === body.data.phoneE164 && !u.deletedAt,
    );
    if (!user) {
      user = {
        id: crypto.randomUUID(),
        phoneE164: body.data.phoneE164,
        role: body.data.role ?? 'commuter',
        deletedAt: null,
      };
      users.set(user.id, user);
    }
    return { token: signJwt(user), user };
  });

  app.delete('/v1/me', { preHandler: requireAuth() }, async (req) => {
    const user = (req as FastifyRequest & { user: AuthUser }).user;
    user.deletedAt = new Date().toISOString();
    return { deleted: true };
  });

  // --- Tickets & Payments (M5, M6, M8) ---
  app.post('/v1/tickets/purchase', { preHandler: requireAuth() }, async (req, reply) => {
    const user = (req as FastifyRequest & { user: AuthUser }).user;
    const body = z
      .object({
        routeId: z.string().min(1),
        passengerCount: z.number().int().min(1).max(10),
        idempotencyKey: z.string().min(8),
        gatewayPaymentId: z.string().optional(),
        signature: z.string().optional(),
      })
      .safeParse(req.body);
    if (!body.success) return reply.code(400).send({ error: 'Invalid request' });

    // Idempotency check: prevent double payment / duplicate ticket
    const existingOrderId = ordersByIdempotency.get(body.data.idempotencyKey);
    if (existingOrderId) {
      const existingTicket = Array.from(tickets.values()).find(
        (t) => t.orderId === existingOrderId,
      );
      const existingOrder = orders.get(existingOrderId);
      return { order: existingOrder, ticket: existingTicket, idempotentReplay: true };
    }

    const route = await adapters.transit.getRouteById(body.data.routeId);
    if (!route) return reply.code(404).send({ error: 'Route not found' });

    // Server-side fare calculation (never trust client amount)
    const amountInr = route.fareInr * body.data.passengerCount;
    const orderId = crypto.randomUUID();
    const gwOrder = await adapters.payment.createOrder({
      amountInr,
      receiptId: orderId,
    });

    const verified = await adapters.payment.verifyPayment({
      gatewayOrderId: gwOrder.gatewayOrderId,
      gatewayPaymentId: body.data.gatewayPaymentId ?? `pay_${orderId.slice(0, 8)}`,
      signature: body.data.signature ?? 'sim_ok',
    });

    const order = {
      id: orderId,
      userId: user.id,
      idempotencyKey: body.data.idempotencyKey,
      gatewayOrderId: gwOrder.gatewayOrderId,
      gatewayPaymentId: body.data.gatewayPaymentId ?? `pay_${orderId.slice(0, 8)}`,
      amountInr,
      status: verified ? ('paid' as const) : ('failed' as const),
      purpose: 'ticket' as const,
    };
    orders.set(orderId, order);
    ordersByIdempotency.set(body.data.idempotencyKey, orderId);

    if (!verified) {
      return reply.code(402).send({ error: 'Payment verification failed', order });
    }

    const ticketId = `NT-${crypto.randomInt(100000, 999999)}`;
    const validUntil = new Date(Date.now() + 2 * 60 * 60 * 1000);
    const qrPayload = qrService.sign({
      jti: ticketId,
      kind: 'ticket',
      sub: user.id,
      routeId: route.id,
      passengers: body.data.passengerCount,
      exp: Math.floor(validUntil.getTime() / 1000),
    });

    const ticket = {
      id: ticketId,
      userId: user.id,
      orderId,
      routeId: route.id,
      farePerPassengerInr: route.fareInr,
      passengerCount: body.data.passengerCount,
      purchasedAt: new Date().toISOString(),
      validUntil: validUntil.toISOString(),
      status: 'active' as const,
      qrPayload,
    };
    tickets.set(ticketId, ticket);

    return { order, ticket, isDemo: adapters.payment.isDemo };
  });

  app.get('/v1/tickets', { preHandler: requireAuth() }, async (req) => {
    const user = (req as FastifyRequest & { user: AuthUser }).user;
    return {
      tickets: Array.from(tickets.values()).filter((t) => t.userId === user.id),
    };
  });

  // --- Passes (M5) ---
  app.post('/v1/passes/apply', { preHandler: requireAuth() }, async (req, reply) => {
    const user = (req as FastifyRequest & { user: AuthUser }).user;
    const body = z
      .object({
        passType: z.enum(['daily', 'monthly', 'student']),
        studentIdRef: z.string().optional(),
      })
      .safeParse(req.body);
    if (!body.success) return reply.code(400).send({ error: 'Invalid pass request' });
    if (body.data.passType === 'student' && !body.data.studentIdRef) {
      return reply.code(400).send({ error: 'studentIdRef required for student pass' });
    }

    const passId = `NP-${crypto.randomInt(100000, 999999)}`;
    const needsApproval = body.data.passType === 'student';
    const validUntil = new Date(
      Date.now() + (body.data.passType === 'daily' ? 24 : 30 * 24) * 3600 * 1000,
    );
    const pass = {
      id: passId,
      userId: user.id,
      passType: body.data.passType,
      status: needsApproval ? ('pending_approval' as const) : ('active' as const),
      studentIdRef: body.data.studentIdRef,
      validUntil: needsApproval ? undefined : validUntil.toISOString(),
      qrPayload: needsApproval
        ? undefined
        : qrService.sign({
            jti: passId,
            kind: 'pass',
            sub: user.id,
            passType: body.data.passType,
            exp: Math.floor(validUntil.getTime() / 1000),
          }),
    };
    passes.set(passId, pass);
    return { pass, fareInr: PASS_FARES_INR[body.data.passType] };
  });

  app.get('/v1/passes', { preHandler: requireAuth() }, async (req) => {
    const user = (req as FastifyRequest & { user: AuthUser }).user;
    return {
      passes: Array.from(passes.values()).filter((p) => p.userId === user.id),
    };
  });

  // --- Signed Webhooks (M6) ---
  app.post('/v1/payments/webhooks', async (req, reply) => {
    const sig = String(req.headers['x-webhook-signature'] ?? '');
    const rawBody = JSON.stringify(req.body ?? {});
    if (!adapters.payment.verifyWebhookSignature(rawBody, sig)) {
      return reply.code(401).send({ error: 'Invalid webhook signature' });
    }
    const body = z
      .object({
        eventId: z.string().min(1),
        gatewayOrderId: z.string().min(1),
        status: z.enum(['paid', 'failed']),
      })
      .safeParse(req.body);
    if (!body.success) return reply.code(400).send({ error: 'Invalid webhook payload' });

    if (webhookEvents.has(body.data.eventId)) {
      return { processed: true, duplicate: true };
    }
    webhookEvents.add(body.data.eventId);

    for (const order of orders.values()) {
      if (order.gatewayOrderId === body.data.gatewayOrderId) {
        order.status = body.data.status;
      }
    }
    return { processed: true, duplicate: false };
  });

  // --- Conductor QR Verification (M7) ---
  app.post(
    '/v1/conductor/verify',
    { preHandler: requireAuth(['conductor', 'admin']) },
    async (req, reply) => {
      const body = z.object({ qrPayload: z.string().min(1) }).safeParse(req.body);
      if (!body.success) return reply.code(400).send({ error: 'Invalid QR' });

      const result = qrService.verifyOffline(body.data.qrPayload);
      if (!result.valid || !result.claims) {
        return reply.code(400).send({ valid: false, reason: result.reason });
      }
      if (result.claims.kind === 'ticket' && redeemedQrs.has(result.claims.jti)) {
        return reply.code(409).send({ valid: false, reason: 'already_used' });
      }
      if (result.claims.kind === 'ticket') {
        redeemedQrs.add(result.claims.jti);
        const t = tickets.get(result.claims.jti);
        if (t) t.status = 'used';
      }
      return { valid: true, claims: result.claims };
    },
  );

  // --- Admin & Audit Log (M8, M10) ---
  app.post(
    '/v1/admin/passes/:passId/review',
    { preHandler: requireAuth(['admin', 'super_admin']) },
    async (req, reply) => {
      const actor = (req as FastifyRequest & { user: AuthUser }).user;
      const { passId } = req.params as { passId: string };
      const body = z
        .object({ decision: z.enum(['approve', 'reject']) })
        .safeParse(req.body);
      if (!body.success) return reply.code(400).send({ error: 'Invalid decision' });

      const pass = passes.get(passId);
      if (!pass) return reply.code(404).send({ error: 'Pass not found' });

      if (body.data.decision === 'approve') {
        const validUntil = new Date(Date.now() + 30 * 24 * 3600 * 1000);
        pass.status = 'active';
        pass.validUntil = validUntil.toISOString();
        pass.qrPayload = qrService.sign({
          jti: pass.id,
          kind: 'pass',
          sub: pass.userId,
          passType: pass.passType,
          exp: Math.floor(validUntil.getTime() / 1000),
        });
      } else {
        pass.status = 'rejected';
      }
      recordAudit(actor, `pass_${body.data.decision}`, 'pass', passId);
      return { pass };
    },
  );

  app.post(
    '/v1/admin/orders/:orderId/refund',
    { preHandler: requireAuth(['admin', 'super_admin']) },
    async (req, reply) => {
      const actor = (req as FastifyRequest & { user: AuthUser }).user;
      const { orderId } = req.params as { orderId: string };
      const order = orders.get(orderId);
      if (!order) return reply.code(404).send({ error: 'Order not found' });
      const res = await adapters.payment.refundPayment({
        gatewayPaymentId: order.gatewayPaymentId ?? '',
        amountInr: order.amountInr,
      });
      if (res.status === 'refunded') order.status = 'refunded';
      recordAudit(actor, 'order_refund', 'payment_order', orderId);
      return { order, refund: res };
    },
  );

  app.post(
    '/v1/admin/alerts',
    { preHandler: requireAuth(['admin', 'super_admin']) },
    async (req, reply) => {
      const actor = (req as FastifyRequest & { user: AuthUser }).user;
      const body = z
        .object({
          title: z.string().min(1),
          description: z.string().min(1),
          severity: z.enum(['info', 'warning', 'error', 'success']),
          affectedRouteIds: z.array(z.string()).default([]),
        })
        .safeParse(req.body);
      if (!body.success) return reply.code(400).send({ error: 'Invalid alert' });

      const alert = {
        id: `alert-${crypto.randomUUID().slice(0, 8)}`,
        ...body.data,
        updatedLabel: 'Just now',
      };
      alerts.push(alert);
      recordAudit(actor, 'alert_create', 'alert', alert.id);
      return { alert };
    },
  );

  app.post('/v1/complaints', { preHandler: requireAuth() }, async (req, reply) => {
    const user = (req as FastifyRequest & { user: AuthUser }).user;
    const body = z
      .object({ category: z.string().min(1), description: z.string().min(1) })
      .safeParse(req.body);
    if (!body.success) return reply.code(400).send({ error: 'Invalid complaint' });
    const c = {
      id: crypto.randomUUID(),
      userId: user.id,
      ...body.data,
      status: 'open',
    };
    complaints.set(c.id, c);
    return { complaint: c };
  });

  app.get(
    '/v1/admin/audit-logs',
    { preHandler: requireAuth(['admin', 'super_admin']) },
    async () => ({ auditLogs }),
  );

  return app;
}
