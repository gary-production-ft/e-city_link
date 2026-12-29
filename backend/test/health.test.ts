import { describe, expect, it } from 'vitest';
import { buildApp } from '../src/app.js';

describe('M1: Health & Config', () => {
  it('returns ok on /health and non-secret config on /v1/config', async () => {
    const app = buildApp();
    const health = await app.inject({ method: 'GET', url: '/health' });
    expect(health.statusCode).toBe(200);
    expect(health.json().status).toBe('ok');

    const cfg = await app.inject({ method: 'GET', url: '/v1/config' });
    expect(cfg.statusCode).toBe(200);
    expect(cfg.json().cityId).toBe('nashik');
    expect(cfg.json().helplineNumber).toBeNull();
  });
});
