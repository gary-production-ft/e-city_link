enum TicketStatus { active, used, expired }

/// Digital bus ticket for Nashik Transit.
class DigitalTicket {
  const DigitalTicket({
    required this.id,
    required this.routeId,
    required this.routeNumber,
    required this.routeName,
    required this.farePerPassengerInr,
    required this.passengerCount,
    required this.purchasedAt,
    required this.validUntil,
    required this.status,
    required this.qrPayload,
  });

  final String id;
  final String routeId;
  final String routeNumber;
  final String routeName;
  final int farePerPassengerInr;
  final int passengerCount;
  final DateTime purchasedAt;
  final DateTime validUntil;
  final TicketStatus status;
  final String qrPayload;

  int get totalFareInr => farePerPassengerInr * passengerCount;

  Duration remainingValidity(DateTime now) {
    final Duration diff = validUntil.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  TicketStatus effectiveStatus(DateTime now) {
    if (status == TicketStatus.used) return TicketStatus.used;
    if (now.isAfter(validUntil)) return TicketStatus.expired;
    return TicketStatus.active;
  }
}
