import '../../domain/models/service_alert.dart';
import '../../domain/repositories/alert_repository.dart';
import '../nashik_mock_data.dart';

class MockAlertRepository implements AlertRepository {
  @override
  Future<List<ServiceAlert>> getAlerts() async {
    return NashikMockData.alerts;
  }
}
