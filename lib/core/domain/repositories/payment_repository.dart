import '../models/digital_ticket.dart';

enum PaymentMethod { upi, card, wallet }

class PaymentReceipt {
  const PaymentReceipt({
    required this.transactionId,
    required this.method,
    required this.amountInr,
    required this.paidAt,
    required this.ticket,
  });

  final String transactionId;
  final PaymentMethod method;
  final int amountInr;
  final DateTime paidAt;
  final DigitalTicket ticket;
}

/// Abstract payment gateway contract.
///
/// Swap [MockPaymentRepository] for a production UPI / Razorpay / NCMC
/// implementation in `paymentRepositoryProvider` when backend is ready.
abstract class PaymentRepository {
  Future<PaymentReceipt> purchaseTicket({
    required String routeId,
    required String routeNumber,
    required String routeName,
    required int farePerPassengerInr,
    required int passengerCount,
    required PaymentMethod method,
  });
}
