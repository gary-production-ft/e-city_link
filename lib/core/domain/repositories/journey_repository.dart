import '../models/journey_plan.dart';

abstract class JourneyRepository {
  Future<List<JourneyPlan>> planJourney({
    required String originName,
    required String destinationName,
    DateTime? departAt,
  });
}
