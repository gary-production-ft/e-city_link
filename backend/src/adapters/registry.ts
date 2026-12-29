import { env } from '../config/env.js';
import { GtfsAdapter } from './gtfs/gtfs_adapter.js';
import type {
  PaymentAdapter,
  SmsAdapter,
  TransitAdapter,
} from './interfaces.js';
import { RazorpayAdapter } from './razorpay/razorpay_adapter.js';
import { PaymentSimulator } from './simulators/payment_simulator.js';
import { SmsSimulator } from './simulators/sms_simulator.js';
import { TransitSimulator } from './simulators/transit_simulator.js';

export interface AdapterRegistry {
  transit: TransitAdapter;
  payment: PaymentAdapter;
  sms: SmsAdapter;
}

export function createAdapters(): AdapterRegistry {
  const transit: TransitAdapter =
    env.TRANSIT_ADAPTER === 'gtfs'
      ? new GtfsAdapter({
          staticUrl: env.GTFS_STATIC_URL,
          vehiclePositionsUrl: env.GTFS_RT_VEHICLE_POSITIONS_URL,
        })
      : new TransitSimulator();

  const payment: PaymentAdapter =
    env.PAYMENT_ADAPTER === 'razorpay'
      ? new RazorpayAdapter(
          env.RAZORPAY_KEY_ID,
          env.RAZORPAY_KEY_SECRET,
          env.RAZORPAY_WEBHOOK_SECRET,
        )
      : new PaymentSimulator();

  const sms: SmsAdapter = new SmsSimulator();

  return { transit, payment, sms };
}
