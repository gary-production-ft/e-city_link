import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/data/nashik_mock_data.dart';
import 'package:nashik_transit/core/data/repositories/mock_journey_repository.dart';
import 'package:nashik_transit/core/data/repositories/mock_live_bus_repository.dart';
import 'package:nashik_transit/core/domain/models/bus.dart';

void main() {
  test('MockJourneyRepository returns empty list for unknown stops',
      () async {
    final MockJourneyRepository repo = MockJourneyRepository();
    final plans = await repo.planJourney(
      originName: 'Unknown Stop XYZ',
      destinationName: 'College Road',
    );
    expect(plans, isEmpty);
  });

  test('MockLiveBusRepository does not jump backwards at stop transition',
      () async {
    final MockLiveBusRepository repo = MockLiveBusRepository(
      tickDuration: const Duration(milliseconds: 5),
    );

    final List<List<Bus>> emissions =
        await repo.watchAllBuses().take(6).toList();
    // Bus 0 is on route 401E. On tick 4 (emission index 4), it should be at
    // stop index 1 (nextStop), not jumping back to stop index 0.
    final Bus initialBus = emissions[0].first;
    final Bus tick3Bus = emissions[3].first;
    final Bus tick4Bus = emissions[4].first;

    final route = NashikMockData.routes.firstWhere(
      (r) => r.id == initialBus.routeId,
    );
    final nextStop = NashikMockData.findStop(
      route.stopIds[(initialBus.currentStopIndex + 1) % route.stopIds.length],
    )!;

    expect(tick3Bus.currentStopIndex, initialBus.currentStopIndex);
    expect(tick4Bus.currentStopIndex,
        (initialBus.currentStopIndex + 1) % route.stopIds.length);
    expect(tick4Bus.location.latitude, closeTo(nextStop.location.latitude, 1e-6));
    expect(
        tick4Bus.location.longitude, closeTo(nextStop.location.longitude, 1e-6));
  });
}
