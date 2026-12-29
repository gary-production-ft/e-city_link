// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Nashik Transit';

  @override
  String get brandTagline => 'Move Smart. Move Green.';

  @override
  String get navHome => 'Home';

  @override
  String get navPlan => 'Plan';

  @override
  String get navLiveMap => 'Live Map';

  @override
  String get navRoutes => 'Routes';

  @override
  String get navTickets => 'Tickets';

  @override
  String get navSettings => 'Settings';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionGetStarted => 'Get Started';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionViewAll => 'View all';

  @override
  String get actionOpenShowcase => 'Design System Showcase';

  @override
  String get statusOnTime => 'On time';

  @override
  String get statusDelayed => 'Delayed';

  @override
  String get statusDisrupted => 'Disrupted';

  @override
  String etaMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get etaLive => 'Live';

  @override
  String get etaScheduled => 'Scheduled';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageChooseSubtitle =>
      'Choose your preferred language for Nashik Transit';

  @override
  String get languagePreviewLabel => 'Live Preview';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMarathi => 'मराठी';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get themeTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get onboardingTitle1 => 'Live Bus Tracking';

  @override
  String get onboardingBody1 =>
      'Watch Citylink buses move in real time along Nashik corridors with accurate arrival ETAs.';

  @override
  String get onboardingTitle2 => 'Smart Journey Planner';

  @override
  String get onboardingBody2 =>
      'Compare direct and transfer routes between Nashik Road, CBS, Panchavati, College Road, and Satpur.';

  @override
  String get onboardingTitle3 => 'Go Green with EVs';

  @override
  String get onboardingBody3 =>
      'Spot zero-emission electric buses at a glance and travel cleaner across the Godavari valley.';

  @override
  String get homeGreetingMorning => 'Good morning, Nashik';

  @override
  String get homeGreetingAfternoon => 'Good afternoon, Nashik';

  @override
  String get homeGreetingEvening => 'Good evening, Nashik';

  @override
  String get homeSearchHint => 'Where to? Search route or stop';

  @override
  String get homeQuickPlan => 'Plan Trip';

  @override
  String get homeQuickRoutes => 'Routes';

  @override
  String get homeQuickLiveMap => 'Live Map';

  @override
  String get homeQuickAlerts => 'Alerts';

  @override
  String get homeNearbyStops => 'Nearby Stops';

  @override
  String get homeUpcomingBuses => 'Upcoming Buses';

  @override
  String get homeServiceAlerts => 'Service Alerts';

  @override
  String get routesTitle => 'Route Discovery';

  @override
  String get routesSearchHint => 'Search route number or area';

  @override
  String get routesFilterAll => 'All';

  @override
  String get routesFilterElectric => 'Electric';

  @override
  String get routesFilterFavourites => 'Favourites';

  @override
  String get routesEmptyTitle => 'No matching routes';

  @override
  String get routesEmptyMessage =>
      'Try clearing your search or switching route filters.';

  @override
  String get routeElectricBadge => 'Electric';

  @override
  String routeFrequency(int minutes) {
    return 'Every $minutes min';
  }

  @override
  String routeFare(int fare) {
    return 'Fare ₹$fare';
  }

  @override
  String routeStopsCount(int count) {
    return '$count stops';
  }

  @override
  String get routeTrackLive => 'Track Live Bus';

  @override
  String get liveNextStop => 'Next Stop';

  @override
  String get liveVehicleDetails => 'Verified Vehicle Details';

  @override
  String get liveVehicleNumber => 'Vehicle No.';

  @override
  String get liveOperator => 'Operator';

  @override
  String get liveOccupancy => 'Occupancy';

  @override
  String get liveAcStatus => 'Air Conditioned';

  @override
  String get liveYes => 'Yes';

  @override
  String get liveNo => 'Standard';

  @override
  String get liveRouteProgress => 'Route Progress';

  @override
  String stopCodeLabel(String code) {
    return 'Stop ID: $code';
  }

  @override
  String get stopRoutesServing => 'Routes Serving This Stop';

  @override
  String get stopLiveArrivals => 'Live & Scheduled Arrivals';

  @override
  String get stopAccessibility => 'Stop Accessibility';

  @override
  String get stopWheelchair => 'Wheelchair Accessible';

  @override
  String get stopShelter => 'Covered Shelter';

  @override
  String get stopDigitalBoard => 'Digital Display';

  @override
  String get plannerOriginLabel => 'From';

  @override
  String get plannerOriginHint => 'Enter origin stop (e.g. CBS)';

  @override
  String get plannerDestLabel => 'To';

  @override
  String get plannerDestHint => 'Enter destination (e.g. College Road)';

  @override
  String get plannerSwap => 'Swap origin and destination';

  @override
  String get plannerLeaveNow => 'Leave now';

  @override
  String get plannerDepartAt => 'Depart at';

  @override
  String get plannerFindRoutes => 'Find Routes';

  @override
  String get plannerItineraries => 'Suggested Itineraries';

  @override
  String get plannerTransfersNone => 'Direct';

  @override
  String plannerTransfersCount(int count) {
    return '$count transfer';
  }

  @override
  String plannerWalkDuration(int minutes) {
    return '$minutes min walk';
  }

  @override
  String plannerTotalDuration(int minutes) {
    return '$minutes min';
  }

  @override
  String get plannerEmptyTitle => 'Plan your Nashik trip';

  @override
  String get plannerEmptyMessage =>
      'Enter an origin and destination stop to compare routes and live ETAs.';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get errorGenericMessage => 'Unable to load transit data right now.';

  @override
  String get ticketsMyTickets => 'My Tickets';

  @override
  String get ticketsActiveTab => 'Active';

  @override
  String get ticketsHistoryTab => 'History';

  @override
  String get ticketsBuyNew => 'Buy Digital Ticket';

  @override
  String get ticketsStatusActive => 'Active';

  @override
  String get ticketsStatusUsed => 'Used';

  @override
  String get ticketsStatusExpired => 'Expired';

  @override
  String ticketsValidFor(String time) {
    return 'Valid for $time';
  }

  @override
  String ticketsPassengers(int count) {
    return '$count passenger(s)';
  }

  @override
  String get ticketsQrHint =>
      'Scan at bus validator • Screen brightness boosted';

  @override
  String get ticketsSelectRoute => 'Select Route';

  @override
  String get ticketsPassengerCountLabel => 'Passengers';

  @override
  String get ticketsFareSummary => 'Fare Summary';

  @override
  String get ticketsPaymentMethod => 'Payment Method (Mocked)';

  @override
  String get ticketsPayUpi => 'UPI';

  @override
  String get ticketsPayCard => 'Debit / Credit Card';

  @override
  String get ticketsPayWallet => 'Transit Wallet';

  @override
  String ticketsConfirmPay(int amount) {
    return 'Confirm & Pay ₹$amount';
  }

  @override
  String get ticketsPurchaseSuccess => 'Ticket Issued!';

  @override
  String get ticketsEmptyActive => 'No active tickets';

  @override
  String get ticketsEmptyActiveMessage =>
      'Purchase a digital ticket to board Citylink buses with a QR pass.';

  @override
  String get profileTitle => 'Commuter Profile';

  @override
  String get profileSubtitle => 'Nashik Citylink Passenger';

  @override
  String get savedPlacesTitle => 'Saved Places';

  @override
  String get savedHome => 'Home';

  @override
  String get savedWork => 'Work';

  @override
  String get savedFavouritesTitle => 'Favourite Routes & Stops';

  @override
  String get a11yTitle => 'Accessibility';

  @override
  String get a11yLargerText => 'Larger Text';

  @override
  String get a11yReducedMotion => 'Reduced Motion';

  @override
  String get a11yHighContrast => 'High-Contrast Mode';

  @override
  String get notifTitle => 'Notification Preferences';

  @override
  String get notifArrivals => 'Arrival Reminders';

  @override
  String get notifArrivalsDesc =>
      'Local alerts when your saved bus is 5 minutes away';

  @override
  String get notifDisruptions => 'Service Disruptions';

  @override
  String get notifDisruptionsDesc =>
      'Diversions and delay notices for your routes';

  @override
  String get notifElectric => 'Electric Fleet Updates';

  @override
  String get notifElectricDesc => 'New zero-emission routes in Nashik';

  @override
  String get notifPushNote =>
      'Local notifications active. Remote push integration is documented for production.';

  @override
  String get aboutTitle => 'About & Privacy';

  @override
  String aboutVersion(String version, String flavor) {
    return 'Version $version ($flavor)';
  }

  @override
  String get privacyPlaceholder =>
      'Your travel preferences stay on-device. No personal location data is sold or shared.';

  @override
  String get offlineBannerText =>
      'Offline mode — showing last known transit data';

  @override
  String get demoBadge => 'Demo';

  @override
  String get demoDataNotice => 'Simulated demo data';

  @override
  String get assistantTalkToPerson112 => 'Talk to a person (112)';

  @override
  String get assistantEmergency112 => 'Emergency: 112';
}
