import type { SmsAdapter } from '../interfaces.js';

export class SmsSimulator implements SmsAdapter {
  readonly isDemo = true;
  public readonly sentOtps: Array<{ phoneE164: string; code: string }> = [];

  async sendOtp(phoneE164: string, code: string): Promise<void> {
    this.sentOtps.push({ phoneE164, code });
    if (process.env.NODE_ENV !== 'test') {
      console.log(`[SMS DEMO] OTP for ${phoneE164}: ${code}`);
    }
  }
}
