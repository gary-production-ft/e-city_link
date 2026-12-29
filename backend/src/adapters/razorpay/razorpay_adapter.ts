import crypto from 'node:crypto';
import type { PaymentAdapter, PaymentOrderResult } from '../interfaces.js';

export class RazorpayAdapter implements PaymentAdapter {
  readonly gatewayName = 'razorpay';
  readonly isDemo = false;

  constructor(
    private readonly keyId: string,
    private readonly keySecret: string,
    private readonly webhookSecret: string,
  ) {}

  async createOrder(input: {
    amountInr: number;
    receiptId: string;
  }): Promise<PaymentOrderResult> {
    const auth = Buffer.from(`${this.keyId}:${this.keySecret}`).toString(
      'base64',
    );
    const res = await fetch('https://api.razorpay.com/v1/orders', {
      method: 'POST',
      headers: {
        Authorization: `Basic ${auth}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        amount: input.amountInr * 100,
        currency: 'INR',
        receipt: input.receiptId,
      }),
    });
    if (!res.ok) {
      throw new Error(`Razorpay order creation failed: ${res.status}`);
    }
    const body = (await res.json()) as { id: string };
    return {
      gatewayOrderId: body.id,
      amountInr: input.amountInr,
      currency: 'INR',
      status: 'created',
      isDemo: false,
    };
  }

  async verifyPayment(input: {
    gatewayOrderId: string;
    gatewayPaymentId: string;
    signature: string;
  }): Promise<boolean> {
    const expected = crypto
      .createHmac('sha256', this.keySecret)
      .update(`${input.gatewayOrderId}|${input.gatewayPaymentId}`)
      .digest('hex');
    return crypto.timingSafeEqual(
      Buffer.from(expected),
      Buffer.from(input.signature),
    );
  }

  verifyWebhookSignature(rawBody: string, signature: string): boolean {
    if (!this.webhookSecret || !signature) return false;
    const expected = crypto
      .createHmac('sha256', this.webhookSecret)
      .update(rawBody)
      .digest('hex');
    if (expected.length !== signature.length) return false;
    return crypto.timingSafeEqual(
      Buffer.from(expected),
      Buffer.from(signature),
    );
  }

  async refundPayment(input: {
    gatewayPaymentId: string;
    amountInr: number;
  }): Promise<{ refundId: string; status: 'refunded' | 'failed' }> {
    const auth = Buffer.from(`${this.keyId}:${this.keySecret}`).toString(
      'base64',
    );
    const res = await fetch(
      `https://api.razorpay.com/v1/payments/${input.gatewayPaymentId}/refund`,
      {
        method: 'POST',
        headers: {
          Authorization: `Basic ${auth}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ amount: input.amountInr * 100 }),
      },
    );
    if (!res.ok) return { refundId: '', status: 'failed' };
    const body = (await res.json()) as { id: string };
    return { refundId: body.id, status: 'refunded' };
  }
}
