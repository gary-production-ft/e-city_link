import '../models/service_alert.dart';

abstract class AlertRepository {
  Future<List<ServiceAlert>> getAlerts();
}
