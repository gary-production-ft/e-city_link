import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/mock_payment_repository.dart';
import '../domain/models/digital_ticket.dart';
import '../domain/repositories/payment_repository.dart';

final Provider<PaymentRepository> paymentRepositoryProvider =
    Provider<PaymentRepository>((ref) => MockPaymentRepository());

/// Manages active and historical digital tickets, persisted in SharedPreferences.
class TicketsNotifier extends Notifier<List<DigitalTicket>> {
  static const String _key = 'saved_tickets';

  @override
  List<DigitalTicket> build() {
    _restore();
    final DateTime now = DateTime.now();
    return <DigitalTicket>[
      DigitalTicket(
        id: 'NT-482910',
        routeId: '401E',
        routeNumber: '401E',
        routeName: 'Green Line: Nashik Rd ↔ Satpur',
        farePerPassengerInr: 30,
        passengerCount: 1,
        purchasedAt: now.subtract(const Duration(minutes: 18)),
        validUntil: now.add(const Duration(hours: 1, minutes: 42)),
        status: TicketStatus.active,
        qrPayload: 'NASHIK_TRANSIT|NT-482910|401E|1|ACTIVE',
      ),
      DigitalTicket(
        id: 'NT-471022',
        routeId: '101',
        routeNumber: '101',
        routeName: 'CBS ↔ Nashik Road Express',
        farePerPassengerInr: 20,
        passengerCount: 2,
        purchasedAt: now.subtract(const Duration(days: 1, hours: 3)),
        validUntil: now.subtract(const Duration(days: 1, hours: 1)),
        status: TicketStatus.used,
        qrPayload: 'NASHIK_TRANSIT|NT-471022|101|2|USED',
      ),
      DigitalTicket(
        id: 'NT-460198',
        routeId: '204A',
        routeNumber: '204A',
        routeName: 'CBS ↔ Gangapur Road',
        farePerPassengerInr: 15,
        passengerCount: 1,
        purchasedAt: now.subtract(const Duration(days: 3)),
        validUntil: now.subtract(const Duration(days: 3)).add(
              const Duration(hours: 2),
            ),
        status: TicketStatus.expired,
        qrPayload: 'NASHIK_TRANSIT|NT-460198|204A|1|EXPIRED',
      ),
    ];
  }

  Future<PaymentReceipt> purchaseTicket({
    required String routeId,
    required String routeNumber,
    required String routeName,
    required int farePerPassengerInr,
    required int passengerCount,
    required PaymentMethod method,
  }) async {
    final PaymentReceipt receipt =
        await ref.read(paymentRepositoryProvider).purchaseTicket(
              routeId: routeId,
              routeNumber: routeNumber,
              routeName: routeName,
              farePerPassengerInr: farePerPassengerInr,
              passengerCount: passengerCount,
              method: method,
            );
    state = <DigitalTicket>[receipt.ticket, ...state];
    await _persist(state);
    return receipt;
  }

  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return;
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    state = decoded
        .map((dynamic e) => DigitalTicket.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> _persist(List<DigitalTicket> tickets) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(
      tickets.map((DigitalTicket t) => t.toJson()).toList(growable: false),
    );
    await prefs.setString(_key, encoded);
  }
}

final NotifierProvider<TicketsNotifier, List<DigitalTicket>> ticketsProvider =
    NotifierProvider<TicketsNotifier, List<DigitalTicket>>(TicketsNotifier.new);
