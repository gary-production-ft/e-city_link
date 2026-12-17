import '../../domain/models/digital_ticket.dart';
import '../../domain/repositories/payment_repository.dart';

/// MOCK PAYMENT IMPLEMENTATION — FOR PROTOTYPE USE ONLY.
///
/// No real money is charged and no external payment gateway is contacted.
/// Replace with a real server-verified payment adapter before production.
class MockPaymentRepository implements PaymentRepository {
  @override
  Future<PaymentReceipt> purchaseTicket({
    required String routeId,
    required String routeNumber,
    required String routeName,
    required int farePerPassengerInr,
    required int passengerCount,
    required PaymentMethod method,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final DateTime now = DateTime.now();
    final String ticketId = 'NT-${now.millisecondsSinceEpoch % 1000000}';
    final DigitalTicket ticket = DigitalTicket(
      id: ticketId,
      routeId: routeId,
      routeNumber: routeNumber,
      routeName: routeName,
      farePerPassengerInr: farePerPassengerInr,
      passengerCount: passengerCount,
      purchasedAt: now,
      validUntil: now.add(const Duration(hours: 2)),
      status: TicketStatus.active,
      qrPayload: 'NASHIK_TRANSIT|$ticketId|$routeNumber|$passengerCount|${now.toIso8601String()}',
    );

    return PaymentReceipt(
      transactionId: 'MOCK-TXN-${now.millisecondsSinceEpoch % 100000}',
      method: method,
      amountInr: ticket.totalFareInr,
      paidAt: now,
      ticket: ticket,
    );
  }
}
