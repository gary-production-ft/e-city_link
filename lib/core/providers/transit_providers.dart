import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/mock_repositories.dart';
import '../domain/models/models.dart';
import '../domain/repositories/repositories.dart';

// Repository Providers (swap to real API implementations here without changing UI)
final Provider<RouteRepository> routeRepositoryProvider =
    Provider<RouteRepository>((ref) => MockRouteRepository());

final Provider<StopRepository> stopRepositoryProvider =
    Provider<StopRepository>((ref) => MockStopRepository());

final Provider<LiveBusRepository> liveBusRepositoryProvider =
    Provider<LiveBusRepository>((ref) => MockLiveBusRepository());

final Provider<JourneyRepository> journeyRepositoryProvider =
    Provider<JourneyRepository>((ref) => MockJourneyRepository());

final Provider<AlertRepository> alertRepositoryProvider =
    Provider<AlertRepository>((ref) => MockAlertRepository());

// Data Providers
final FutureProvider<List<BusRoute>> routesProvider =
    FutureProvider<List<BusRoute>>((ref) {
  return ref.watch(routeRepositoryProvider).getRoutes();
});

final FutureProviderFamily<BusRoute?, String> routeByIdProvider =
    FutureProvider.family<BusRoute?, String>((ref, id) {
  return ref.watch(routeRepositoryProvider).getRouteById(id);
});

final FutureProvider<List<BusStop>> stopsProvider =
    FutureProvider<List<BusStop>>((ref) {
  return ref.watch(stopRepositoryProvider).getStops();
});

final FutureProvider<List<BusStop>> nearbyStopsProvider =
    FutureProvider<List<BusStop>>((ref) {
  return ref.watch(stopRepositoryProvider).getNearbyStops(limit: 4);
});

final FutureProviderFamily<BusStop?, String> stopByIdProvider =
    FutureProvider.family<BusStop?, String>((ref, id) {
  return ref.watch(stopRepositoryProvider).getStopById(id);
});

final FutureProviderFamily<List<Arrival>, String> stopArrivalsProvider =
    FutureProvider.family<List<Arrival>, String>((ref, stopId) {
  return ref.watch(stopRepositoryProvider).getArrivalsForStop(stopId);
});

final StreamProvider<List<Bus>> liveBusesProvider =
    StreamProvider<List<Bus>>((ref) {
  return ref.watch(liveBusRepositoryProvider).watchAllBuses();
});

final StreamProviderFamily<List<Bus>, String> routeLiveBusesProvider =
    StreamProvider.family<List<Bus>, String>((ref, routeId) {
  return ref.watch(liveBusRepositoryProvider).watchBusesForRoute(routeId);
});

final StreamProviderFamily<Bus?, String> liveBusByIdProvider =
    StreamProvider.family<Bus?, String>((ref, busId) {
  return ref.watch(liveBusRepositoryProvider).watchBusById(busId);
});

final FutureProvider<List<ServiceAlert>> alertsProvider =
    FutureProvider<List<ServiceAlert>>((ref) {
  return ref.watch(alertRepositoryProvider).getAlerts();
});
