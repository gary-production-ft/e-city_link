import Fastify, { type FastifyInstance } from 'fastify';
import { env } from './config/env.js';

export function buildApp(): FastifyInstance {
  const app = Fastify({ logger: env.NODE_ENV !== 'test' });

  app.get('/health', async () => ({
    status: 'ok',
    adapters: {
      transit: env.TRANSIT_ADAPTER,
      payment: env.PAYMENT_ADAPTER,
      sms: env.SMS_ADAPTER,
    },
    isDemo: env.TRANSIT_ADAPTER === 'simulator',
  }));

  app.get('/v1/config', async () => ({
    cityId: 'nashik',
    helplineNumber: env.HELPLINE_NUMBER || null,
    isDemo: env.TRANSIT_ADAPTER === 'simulator',
  }));

  return app;
}
