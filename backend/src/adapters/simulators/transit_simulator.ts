import type {
  ArrivalDto,
  LiveBusDto,
  RouteDto,
  StopDto,
  TransitAdapter,
} from '../interfaces.js';

const DEMO_STOPS: StopDto[] = [
  {
    id: 'cbs',
    code: 'NK-001',
    name: 'CBS (Central Bus Stand)',
    area: 'City Centre',
    location: { lat: 19.9969, lng: 73.7834 },
    routeIds: ['101', '204A', '401E'],
    isWheelchairAccessible: true,
    hasShelter: true,
    hasDigitalDisplay: true,
  },
  {
    id: 'college-road',
    code: 'NK-002',
    name: 'College Road',
    area: 'College Road',
    location: { lat: 20.0056, lng: 73.7602 },
    routeIds: ['204A', '401E'],
    isWheelchairAccessible: true,
    hasShelter: true,
    hasDigitalDisplay: false,
  },
  {
    id: 'nashik-road',
    code: 'NK-003',
    name: 'Nashik Road Railway Station',
    area: 'Nashik Road',
    location: { lat: 19.9493, lng: 73.8421 },
    routeIds: ['101', '401E'],
    isWheelchairAccessible: true,
    hasShelter: true,
    hasDigitalDisplay: true,
  },
  {
    id: 'satpur',
    code: 'NK-004',
    name: 'Satpur Bus Stop',
    area: 'Satpur',
    location: { lat: 19.9935, lng: 73.7262 },
    routeIds: ['401E'],
    isWheelchairAccessible: false,
    hasShelter: true,
    hasDigitalDisplay: false,
  },
];

const DEMO_ROUTES: RouteDto[] = [
  {
    id: '401E',
    number: '401E',
    name: 'Green Line: Nashik Rd ↔ Satpur (Demo)',
    origin: 'Nashik Road Railway Station',
    destination: 'Satpur Bus Stop',
    stopIds: ['nashik-road', 'cbs', 'college-road', 'satpur'],
    polyline: [
      { lat: 19.9493, lng: 73.8421 },
      { lat: 19.9969, lng: 73.7834 },
      { lat: 20.0056, lng: 73.7602 },
      { lat: 19.9935, lng: 73.7262 },
    ],
    isElectric: true,
    frequencyMinutes: 10,
    fareInr: 30,
    operatingHours: '06:00 – 22:30',
  },
  {
    id: '101',
    number: '101',
    name: 'CBS ↔ Nashik Road Express (Demo)',
    origin: 'CBS (Central Bus Stand)',
    destination: 'Nashik Road Railway Station',
    stopIds: ['cbs', 'nashik-road'],
    polyline: [
      { lat: 19.9969, lng: 73.7834 },
      { lat: 19.9493, lng: 73.8421 },
    ],
    isElectric: false,
    frequencyMinutes: 12,
    fareInr: 20,
    operatingHours: '05:30 – 23:00',
  },
  {
    id: '204A',
    number: '204A',
    name: 'CBS ↔ College Road (Demo)',
    origin: 'CBS (Central Bus Stand)',
    destination: 'College Road',
    stopIds: ['cbs', 'college-road'],
    polyline: [
      { lat: 19.9969, lng: 73.7834 },
      { lat: 20.0056, lng: 73.7602 },
    ],
    isElectric: true,
    frequencyMinutes: 15,
    fareInr: 15,
    operatingHours: '06:30 – 21:30',
  },
];

export class TransitSimulator implements TransitAdapter {
  readonly isDemo = true;
  private tick = 0;

  async getRoutes(query?: { q?: string; electric?: boolean }) {
    let routes = DEMO_ROUTES;
    if (query?.electric !== undefined) {
      routes = routes.filter((r) => r.isElectric === query.electric);
    }
    if (query?.q) {
      const q = query.q.toLowerCase();
      routes = routes.filter(
        (r) =>
          r.number.toLowerCase().includes(q) ||
          r.name.toLowerCase().includes(q),
      );
    }
    return {
      routes,
      lastUpdatedAt: new Date().toISOString(),
      isDemo: true,
    };
  }

  async getRouteById(routeId: string) {
    return DEMO_ROUTES.find((r) => r.id === routeId) ?? null;
  }

  async getStops(query?: { q?: string; lat?: number; lng?: number }) {
    let stops = DEMO_STOPS;
    if (query?.q) {
      const q = query.q.toLowerCase();
      stops = stops.filter(
        (s) =>
          s.name.toLowerCase().includes(q) || s.area.toLowerCase().includes(q),
      );
    }
    return {
      stops,
      lastUpdatedAt: new Date().toISOString(),
      isDemo: true,
    };
  }

  async getStopArrivals(stopId: string) {
    const now = new Date().toISOString();
    const stopRoutes = DEMO_ROUTES.filter((r) => r.stopIds.includes(stopId));
    const arrivals: ArrivalDto[] = stopRoutes.map((r, idx) => ({
      routeId: r.id,
      routeNumber: r.number,
      destination: r.destination,
      busId: `demo-bus-${r.id.toLowerCase()}-1`,
      etaMinutes: 3 + idx * 4,
      isLive: true,
      isElectric: r.isElectric,
      status: 'success',
      lastUpdatedAt: now,
      isDemo: true,
    }));
    return { arrivals, lastUpdatedAt: now, isDemo: true };
  }

  async getLiveBuses(routeId?: string) {
    this.tick++;
    const now = new Date().toISOString();
    const routes = routeId
      ? DEMO_ROUTES.filter((r) => r.id === routeId)
      : DEMO_ROUTES;

    const buses: LiveBusDto[] = routes.map((r) => {
      const idx = this.tick % r.stopIds.length;
      const nextIdx = (idx + 1) % r.stopIds.length;
      const nextStop =
        DEMO_STOPS.find((s) => s.id === r.stopIds[nextIdx]) ?? DEMO_STOPS[0];
      return {
        id: `demo-bus-${r.id.toLowerCase()}-1`,
        routeId: r.id,
        routeNumber: r.number,
        vehicleNumber: `MH-15-DEMO-${r.number}`,
        operatorName: 'Nashik Citylink (Demo)',
        isElectric: r.isElectric,
        isVerified: true,
        hasAc: r.isElectric,
        capacityPercent: 45,
        location: nextStop.location,
        currentStopIndex: idx,
        nextStopId: nextStop.id,
        nextStopName: nextStop.name,
        etaMinutes: 4,
        status: 'success',
        lastUpdatedAt: now,
        isDemo: true,
      };
    });

    return {
      buses,
      lastUpdatedAt: now,
      isDemo: true,
      feedStatus: 'ok' as const,
    };
  }
}
