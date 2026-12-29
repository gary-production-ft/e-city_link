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

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'routeId': routeId,
        'routeNumber': routeNumber,
        'routeName': routeName,
        'farePerPassengerInr': farePerPassengerInr,
        'passengerCount': passengerCount,
        'purchasedAt': purchasedAt.toIso8601String(),
        'validUntil': validUntil.toIso8601String(),
        'status': status.name,
        'qrPayload': qrPayload,
      };

  factory DigitalTicket.fromJson(Map<String, dynamic> json) {
    return DigitalTicket(
      id: json['id'] as String,
      routeId: json['routeId'] as String,
      routeNumber: json['routeNumber'] as String,
      routeName: json['routeName'] as String,
      farePerPassengerInr: json['farePerPassengerInr'] as int,
      passengerCount: json['passengerCount'] as int,
      purchasedAt: DateTime.parse(json['purchasedAt'] as String),
      validUntil: DateTime.parse(json['validUntil'] as String),
      status: TicketStatus.values.firstWhere(
        (TicketStatus s) => s.name == json['status'],
        orElse: () => TicketStatus.active,
      ),
      qrPayload: json['qrPayload'] as String,
    );
  }
}
