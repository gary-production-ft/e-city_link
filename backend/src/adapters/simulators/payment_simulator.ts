import crypto from 'node:crypto';
import type { PaymentAdapter, PaymentOrderResult } from '../interfaces.js';

export class PaymentSimulator implements PaymentAdapter {
  readonly gatewayName = 'simulator';
  readonly isDemo = true;

  async createOrder(input: {
    amountInr: number;
    receiptId: string;
  }): Promise<PaymentOrderResult> {
    return {
      gatewayOrderId: `sim_order_${crypto.randomUUID().slice(0, 12)}`,
      amountInr: input.amountInr,
      currency: 'INR',
      status: 'created',
      isDemo: true,
    };
  }

  async verifyPayment(input: {
    gatewayOrderId: string;
    gatewayPaymentId: string;
    signature: string;
  }): Promise<boolean> {
    return (
      input.gatewayOrderId.startsWith('sim_order_') &&
      input.gatewayPaymentId.length > 0 &&
      input.signature !== 'invalid'
    );
  }

  verifyWebhookSignature(_rawBody: string, signature: string): boolean {
    return signature === 'sim_valid_sig';
  }

  async refundPayment(input: {
    gatewayPaymentId: string;
    amountInr: number;
  }): Promise<{ refundId: string; status: 'refunded' | 'failed' }> {
    return {
      refundId: `sim_refund_${crypto.randomUUID().slice(0, 10)}`,
      status: 'refunded',
    };
  }
}
