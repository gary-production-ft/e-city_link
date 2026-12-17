import 'package:flutter_test/flutter_test.dart';
import 'package:nashik_transit/core/data/repositories/mock_repositories.dart';
import 'package:nashik_transit/core/domain/models/models.dart';

void main() {
  group('Mock Repositories', () {
    test('MockRouteRepository returns 8 routes and filters electric/search',
        () async {
      final MockRouteRepository repo = MockRouteRepository();
      final List<BusRoute> all = await repo.getRoutes();
      expect(all.length, 8);

      final List<BusRoute> electric =
          await repo.searchRoutes('', electricOnly: true);
      expect(electric.isNotEmpty, isTrue);
      expect(electric.every((r) => r.isElectric), isTrue);

      final List<BusRoute> searched = await repo.searchRoutes('401E');
      expect(searched.length, 1);
      expect(searched.first.number, '401E');
    });

    test('MockStopRepository returns 30+ stops and sorted arrivals', () async {
      final MockStopRepository repo = MockStopRepository();
      final List<BusStop> stops = await repo.getStops();
      expect(stops.length, greaterThanOrEqualTo(30));

      final BusStop? cbs = await repo.getStopById('cbs');
      expect(cbs, isNotNull);
      expect(cbs!.code, 'NK-001');

      final List<Arrival> arrivals = await repo.getArrivalsForStop('cbs');
      expect(arrivals, isNotEmpty);
      for (int i = 1; i < arrivals.length; i++) {
        expect(
          arrivals[i].etaMinutes,
          greaterThanOrEqualTo(arrivals[i - 1].etaMinutes),
        );
      }
    });

    test('MockLiveBusRepository emits live position updates', () async {
      final MockLiveBusRepository repo = MockLiveBusRepository(
        tickDuration: const Duration(milliseconds: 20),
      );
      final List<List<Bus>> emissions =
          await repo.watchAllBuses().take(2).toList();
      expect(emissions.length, 2);
      expect(emissions.first, isNotEmpty);
      expect(emissions.last.length, emissions.first.length);
    });

    test('MockJourneyRepository plans direct and transfer itineraries',
        () async {
      final MockJourneyRepository repo = MockJourneyRepository();

      final List<JourneyPlan> plans = await repo.planJourney(
        originName: 'CBS',
        destinationName: 'College Road',
      );
      expect(plans.length, greaterThanOrEqualTo(2));
      expect(plans.first.totalDurationMinutes, greaterThan(0));
      expect(plans.first.totalFareInr, greaterThan(0));
      expect(plans.first.segments, isNotEmpty);

      final List<JourneyPlan> empty = await repo.planJourney(
        originName: '',
        destinationName: 'College Road',
      );
      expect(empty, isEmpty);
    });
  });
}
