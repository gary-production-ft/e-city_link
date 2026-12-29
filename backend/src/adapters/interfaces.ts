export interface GeoPoint {
  lat: number;
  lng: number;
}

export interface RouteDto {
  id: string;
  number: string;
  name: string;
  origin: string;
  destination: string;
  stopIds: string[];
  polyline: GeoPoint[];
  isElectric: boolean;
  frequencyMinutes: number;
  fareInr: number;
  operatingHours: string;
}

export interface StopDto {
  id: string;
  code: string;
  name: string;
  area: string;
  location: GeoPoint;
  routeIds: string[];
  isWheelchairAccessible: boolean;
  hasShelter: boolean;
  hasDigitalDisplay: boolean;
}

export interface ArrivalDto {
  routeId: string;
  routeNumber: string;
  destination: string;
  busId: string;
  etaMinutes: number;
  isLive: boolean;
  isElectric: boolean;
  status: 'success' | 'warning' | 'error';
  lastUpdatedAt: string;
  isDemo: boolean;
}

export interface LiveBusDto {
  id: string;
  routeId: string;
  routeNumber: string;
  vehicleNumber: string;
  operatorName: string;
  isElectric: boolean;
  isVerified: boolean;
  hasAc: boolean;
  capacityPercent: number;
  location: GeoPoint;
  currentStopIndex: number;
  nextStopId: string;
  nextStopName: string;
  etaMinutes: number;
  status: 'success' | 'warning' | 'error';
  lastUpdatedAt: string;
  isDemo: boolean;
}

export interface TransitAdapter {
  readonly isDemo: boolean;
  getRoutes(query?: { q?: string; electric?: boolean }): Promise<{
    routes: RouteDto[];
    lastUpdatedAt: string;
    isDemo: boolean;
  }>;
  getRouteById(routeId: string): Promise<RouteDto | null>;
  getStops(query?: { q?: string; lat?: number; lng?: number }): Promise<{
    stops: StopDto[];
    lastUpdatedAt: string;
    isDemo: boolean;
  }>;
  getStopArrivals(stopId: string): Promise<{
    arrivals: ArrivalDto[];
    lastUpdatedAt: string;
    isDemo: boolean;
  }>;
  getLiveBuses(routeId?: string): Promise<{
    buses: LiveBusDto[];
    lastUpdatedAt: string;
    isDemo: boolean;
    feedStatus: 'ok' | 'degraded';
  }>;
}

export interface PaymentOrderResult {
  gatewayOrderId: string;
  amountInr: number;
  currency: 'INR';
  status: 'created' | 'paid' | 'failed';
  isDemo: boolean;
}

export interface PaymentAdapter {
  readonly gatewayName: string;
  readonly isDemo: boolean;
  createOrder(input: {
    amountInr: number;
    receiptId: string;
  }): Promise<PaymentOrderResult>;
  verifyPayment(input: {
    gatewayOrderId: string;
    gatewayPaymentId: string;
    signature: string;
  }): Promise<boolean>;
  verifyWebhookSignature(rawBody: string, signature: string): boolean;
  refundPayment(input: {
    gatewayPaymentId: string;
    amountInr: number;
  }): Promise<{ refundId: string; status: 'refunded' | 'failed' }>;
}

export interface SmsAdapter {
  readonly isDemo: boolean;
  sendOtp(phoneE164: string, code: string): Promise<void>;
}
