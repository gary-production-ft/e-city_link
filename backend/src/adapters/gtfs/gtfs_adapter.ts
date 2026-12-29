import type {
  ArrivalDto,
  LiveBusDto,
  RouteDto,
  StopDto,
  TransitAdapter,
} from '../interfaces.js';

export interface GtfsAdapterConfig {
  staticUrl: string;
  vehiclePositionsUrl: string;
  fetcher?: typeof fetch;
}

/**
 * GTFS Static & GTFS-Realtime adapter.
 * Falls back to cached routes/stops and marks live feed as `degraded` on outage.
 */
export class GtfsAdapter implements TransitAdapter {
  readonly isDemo = false;
  private cachedRoutes: RouteDto[] = [];
  private cachedStops: StopDto[] = [];
  private lastUpdatedAt = new Date(0).toISOString();
  private readonly fetcher: typeof fetch;

  constructor(private readonly config: GtfsAdapterConfig) {
    this.fetcher = config.fetcher ?? fetch;
  }

  async getRoutes(query?: { q?: string; electric?: boolean }) {
    try {
      if (this.config.staticUrl) {
        const res = await this.fetcher(this.config.staticUrl);
        if (res.ok) {
          const data = (await res.json()) as { routes?: RouteDto[] };
          if (Array.isArray(data.routes)) {
            this.cachedRoutes = data.routes;
            this.lastUpdatedAt = new Date().toISOString();
          }
        }
      }
    } catch {
      // Feed outage: serve cached routes
    }
    let routes = this.cachedRoutes;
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
    return { routes, lastUpdatedAt: this.lastUpdatedAt, isDemo: false };
  }

  async getRouteById(routeId: string) {
    const { routes } = await this.getRoutes();
    return routes.find((r) => r.id === routeId) ?? null;
  }

  async getStops(query?: { q?: string; lat?: number; lng?: number }) {
    let stops = this.cachedStops;
    if (query?.q) {
      const q = query.q.toLowerCase();
      stops = stops.filter((s) => s.name.toLowerCase().includes(q));
    }
    return { stops, lastUpdatedAt: this.lastUpdatedAt, isDemo: false };
  }

  async getStopArrivals(_stopId: string): Promise<{
    arrivals: ArrivalDto[];
    lastUpdatedAt: string;
    isDemo: boolean;
  }> {
    return {
      arrivals: [],
      lastUpdatedAt: this.lastUpdatedAt,
      isDemo: false,
    };
  }

  async getLiveBuses(routeId?: string): Promise<{
    buses: LiveBusDto[];
    lastUpdatedAt: string;
    isDemo: boolean;
    feedStatus: 'ok' | 'degraded';
  }> {
    try {
      if (!this.config.vehiclePositionsUrl) {
        return {
          buses: [],
          lastUpdatedAt: this.lastUpdatedAt,
          isDemo: false,
          feedStatus: 'degraded',
        };
      }
      const res = await this.fetcher(this.config.vehiclePositionsUrl);
      if (!res.ok) {
        throw new Error(`GTFS-RT HTTP ${res.status}`);
      }
      const data = (await res.json()) as { buses?: LiveBusDto[] };
      const now = new Date().toISOString();
      this.lastUpdatedAt = now;
      const buses = (data.buses ?? []).filter(
        (b) => !routeId || b.routeId === routeId,
      );
      return { buses, lastUpdatedAt: now, isDemo: false, feedStatus: 'ok' };
    } catch {
      return {
        buses: [],
        lastUpdatedAt: this.lastUpdatedAt,
        isDemo: false,
        feedStatus: 'degraded',
      };
    }
  }
}
