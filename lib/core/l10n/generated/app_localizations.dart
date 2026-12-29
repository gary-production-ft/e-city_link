import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Nashik Transit'**
  String get appName;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'Move Smart. Move Green.'**
  String get brandTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navLiveMap.
  ///
  /// In en, this message translates to:
  /// **'Live Map'**
  String get navLiveMap;

  /// No description provided for @navRoutes.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get navRoutes;

  /// No description provided for @navTickets.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get navTickets;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get actionGetStarted;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @actionViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get actionViewAll;

  /// No description provided for @actionOpenShowcase.
  ///
  /// In en, this message translates to:
  /// **'Design System Showcase'**
  String get actionOpenShowcase;

  /// No description provided for @statusOnTime.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get statusOnTime;

  /// No description provided for @statusDelayed.
  ///
  /// In en, this message translates to:
  /// **'Delayed'**
  String get statusDelayed;

  /// No description provided for @statusDisrupted.
  ///
  /// In en, this message translates to:
  /// **'Disrupted'**
  String get statusDisrupted;

  /// No description provided for @etaMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String etaMinutes(int minutes);

  /// No description provided for @etaLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get etaLive;

  /// No description provided for @etaScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get etaScheduled;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageChooseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language for Nashik Transit'**
  String get languageChooseSubtitle;

  /// No description provided for @languagePreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Live Preview'**
  String get languagePreviewLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMarathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी'**
  String get languageMarathi;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Live Bus Tracking'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Watch Citylink buses move in real time along Nashik corridors with accurate arrival ETAs.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Smart Journey Planner'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Compare direct and transfer routes between Nashik Road, CBS, Panchavati, College Road, and Satpur.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Go Green with EVs'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Spot zero-emission electric buses at a glance and travel cleaner across the Godavari valley.'**
  String get onboardingBody3;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, Nashik'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, Nashik'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, Nashik'**
  String get homeGreetingEvening;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Where to? Search route or stop'**
  String get homeSearchHint;

  /// No description provided for @homeQuickPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan Trip'**
  String get homeQuickPlan;

  /// No description provided for @homeQuickRoutes.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get homeQuickRoutes;

  /// No description provided for @homeQuickLiveMap.
  ///
  /// In en, this message translates to:
  /// **'Live Map'**
  String get homeQuickLiveMap;

  /// No description provided for @homeQuickAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get homeQuickAlerts;

  /// No description provided for @homeNearbyStops.
  ///
  /// In en, this message translates to:
  /// **'Nearby Stops'**
  String get homeNearbyStops;

  /// No description provided for @homeUpcomingBuses.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Buses'**
  String get homeUpcomingBuses;

  /// No description provided for @homeServiceAlerts.
  ///
  /// In en, this message translates to:
  /// **'Service Alerts'**
  String get homeServiceAlerts;

  /// No description provided for @routesTitle.
  ///
  /// In en, this message translates to:
  /// **'Route Discovery'**
  String get routesTitle;

  /// No description provided for @routesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search route number or area'**
  String get routesSearchHint;

  /// No description provided for @routesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get routesFilterAll;

  /// No description provided for @routesFilterElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get routesFilterElectric;

  /// No description provided for @routesFilterFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get routesFilterFavourites;

  /// No description provided for @routesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching routes'**
  String get routesEmptyTitle;

  /// No description provided for @routesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Try clearing your search or switching route filters.'**
  String get routesEmptyMessage;

  /// No description provided for @routeElectricBadge.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get routeElectricBadge;

  /// No description provided for @routeFrequency.
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} min'**
  String routeFrequency(int minutes);

  /// No description provided for @routeFare.
  ///
  /// In en, this message translates to:
  /// **'Fare ₹{fare}'**
  String routeFare(int fare);

  /// No description provided for @routeStopsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stops'**
  String routeStopsCount(int count);

  /// No description provided for @routeTrackLive.
  ///
  /// In en, this message translates to:
  /// **'Track Live Bus'**
  String get routeTrackLive;

  /// No description provided for @liveNextStop.
  ///
  /// In en, this message translates to:
  /// **'Next Stop'**
  String get liveNextStop;

  /// No description provided for @liveVehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Verified Vehicle Details'**
  String get liveVehicleDetails;

  /// No description provided for @liveVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle No.'**
  String get liveVehicleNumber;

  /// No description provided for @liveOperator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get liveOperator;

  /// No description provided for @liveOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Occupancy'**
  String get liveOccupancy;

  /// No description provided for @liveAcStatus.
  ///
  /// In en, this message translates to:
  /// **'Air Conditioned'**
  String get liveAcStatus;

  /// No description provided for @liveYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get liveYes;

  /// No description provided for @liveNo.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get liveNo;

  /// No description provided for @liveRouteProgress.
  ///
  /// In en, this message translates to:
  /// **'Route Progress'**
  String get liveRouteProgress;

  /// No description provided for @stopCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop ID: {code}'**
  String stopCodeLabel(String code);

  /// No description provided for @stopRoutesServing.
  ///
  /// In en, this message translates to:
  /// **'Routes Serving This Stop'**
  String get stopRoutesServing;

  /// No description provided for @stopLiveArrivals.
  ///
  /// In en, this message translates to:
  /// **'Live & Scheduled Arrivals'**
  String get stopLiveArrivals;

  /// No description provided for @stopAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Stop Accessibility'**
  String get stopAccessibility;

  /// No description provided for @stopWheelchair.
  ///
  /// In en, this message translates to:
  /// **'Wheelchair Accessible'**
  String get stopWheelchair;

  /// No description provided for @stopShelter.
  ///
  /// In en, this message translates to:
  /// **'Covered Shelter'**
  String get stopShelter;

  /// No description provided for @stopDigitalBoard.
  ///
  /// In en, this message translates to:
  /// **'Digital Display'**
  String get stopDigitalBoard;

  /// No description provided for @plannerOriginLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get plannerOriginLabel;

  /// No description provided for @plannerOriginHint.
  ///
  /// In en, this message translates to:
  /// **'Enter origin stop (e.g. CBS)'**
  String get plannerOriginHint;

  /// No description provided for @plannerDestLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get plannerDestLabel;

  /// No description provided for @plannerDestHint.
  ///
  /// In en, this message translates to:
  /// **'Enter destination (e.g. College Road)'**
  String get plannerDestHint;

  /// No description provided for @plannerSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap origin and destination'**
  String get plannerSwap;

  /// No description provided for @plannerLeaveNow.
  ///
  /// In en, this message translates to:
  /// **'Leave now'**
  String get plannerLeaveNow;

  /// No description provided for @plannerDepartAt.
  ///
  /// In en, this message translates to:
  /// **'Depart at'**
  String get plannerDepartAt;

  /// No description provided for @plannerFindRoutes.
  ///
  /// In en, this message translates to:
  /// **'Find Routes'**
  String get plannerFindRoutes;

  /// No description provided for @plannerItineraries.
  ///
  /// In en, this message translates to:
  /// **'Suggested Itineraries'**
  String get plannerItineraries;

  /// No description provided for @plannerTransfersNone.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get plannerTransfersNone;

  /// No description provided for @plannerTransfersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} transfer'**
  String plannerTransfersCount(int count);

  /// No description provided for @plannerWalkDuration.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min walk'**
  String plannerWalkDuration(int minutes);

  /// No description provided for @plannerTotalDuration.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String plannerTotalDuration(int minutes);

  /// No description provided for @plannerEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan your Nashik trip'**
  String get plannerEmptyTitle;

  /// No description provided for @plannerEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter an origin and destination stop to compare routes and live ETAs.'**
  String get plannerEmptyMessage;

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// No description provided for @errorGenericMessage.
  ///
  /// In en, this message translates to:
  /// **'Unable to load transit data right now.'**
  String get errorGenericMessage;

  /// No description provided for @ticketsMyTickets.
  ///
  /// In en, this message translates to:
  /// **'My Tickets'**
  String get ticketsMyTickets;

  /// No description provided for @ticketsActiveTab.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ticketsActiveTab;

  /// No description provided for @ticketsHistoryTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get ticketsHistoryTab;

  /// No description provided for @ticketsBuyNew.
  ///
  /// In en, this message translates to:
  /// **'Buy Digital Ticket'**
  String get ticketsBuyNew;

  /// No description provided for @ticketsStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ticketsStatusActive;

  /// No description provided for @ticketsStatusUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get ticketsStatusUsed;

  /// No description provided for @ticketsStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get ticketsStatusExpired;

  /// No description provided for @ticketsValidFor.
  ///
  /// In en, this message translates to:
  /// **'Valid for {time}'**
  String ticketsValidFor(String time);

  /// No description provided for @ticketsPassengers.
  ///
  /// In en, this message translates to:
  /// **'{count} passenger(s)'**
  String ticketsPassengers(int count);

  /// No description provided for @ticketsQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan at bus validator • Screen brightness boosted'**
  String get ticketsQrHint;

  /// No description provided for @ticketsSelectRoute.
  ///
  /// In en, this message translates to:
  /// **'Select Route'**
  String get ticketsSelectRoute;

  /// No description provided for @ticketsPassengerCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Passengers'**
  String get ticketsPassengerCountLabel;

  /// No description provided for @ticketsFareSummary.
  ///
  /// In en, this message translates to:
  /// **'Fare Summary'**
  String get ticketsFareSummary;

  /// No description provided for @ticketsPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method (Mocked)'**
  String get ticketsPaymentMethod;

  /// No description provided for @ticketsPayUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get ticketsPayUpi;

  /// No description provided for @ticketsPayCard.
  ///
  /// In en, this message translates to:
  /// **'Debit / Credit Card'**
  String get ticketsPayCard;

  /// No description provided for @ticketsPayWallet.
  ///
  /// In en, this message translates to:
  /// **'Transit Wallet'**
  String get ticketsPayWallet;

  /// No description provided for @ticketsConfirmPay.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Pay ₹{amount}'**
  String ticketsConfirmPay(int amount);

  /// No description provided for @ticketsPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ticket Issued!'**
  String get ticketsPurchaseSuccess;

  /// No description provided for @ticketsEmptyActive.
  ///
  /// In en, this message translates to:
  /// **'No active tickets'**
  String get ticketsEmptyActive;

  /// No description provided for @ticketsEmptyActiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Purchase a digital ticket to board Citylink buses with a QR pass.'**
  String get ticketsEmptyActiveMessage;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Commuter Profile'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nashik Citylink Passenger'**
  String get profileSubtitle;

  /// No description provided for @savedPlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Places'**
  String get savedPlacesTitle;

  /// No description provided for @savedHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get savedHome;

  /// No description provided for @savedWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get savedWork;

  /// No description provided for @savedFavouritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favourite Routes & Stops'**
  String get savedFavouritesTitle;

  /// No description provided for @a11yTitle.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get a11yTitle;

  /// No description provided for @a11yLargerText.
  ///
  /// In en, this message translates to:
  /// **'Larger Text'**
  String get a11yLargerText;

  /// No description provided for @a11yReducedMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduced Motion'**
  String get a11yReducedMotion;

  /// No description provided for @a11yHighContrast.
  ///
  /// In en, this message translates to:
  /// **'High-Contrast Mode'**
  String get a11yHighContrast;

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notifTitle;

  /// No description provided for @notifArrivals.
  ///
  /// In en, this message translates to:
  /// **'Arrival Reminders'**
  String get notifArrivals;

  /// No description provided for @notifArrivalsDesc.
  ///
  /// In en, this message translates to:
  /// **'Local alerts when your saved bus is 5 minutes away'**
  String get notifArrivalsDesc;

  /// No description provided for @notifDisruptions.
  ///
  /// In en, this message translates to:
  /// **'Service Disruptions'**
  String get notifDisruptions;

  /// No description provided for @notifDisruptionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Diversions and delay notices for your routes'**
  String get notifDisruptionsDesc;

  /// No description provided for @notifElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric Fleet Updates'**
  String get notifElectric;

  /// No description provided for @notifElectricDesc.
  ///
  /// In en, this message translates to:
  /// **'New zero-emission routes in Nashik'**
  String get notifElectricDesc;

  /// No description provided for @notifPushNote.
  ///
  /// In en, this message translates to:
  /// **'Local notifications active. Remote push integration is documented for production.'**
  String get notifPushNote;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About & Privacy'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({flavor})'**
  String aboutVersion(String version, String flavor);

  /// No description provided for @privacyPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Your travel preferences stay on-device. No personal location data is sold or shared.'**
  String get privacyPlaceholder;

  /// No description provided for @offlineBannerText.
  ///
  /// In en, this message translates to:
  /// **'Offline mode — showing last known transit data'**
  String get offlineBannerText;

  /// No description provided for @demoBadge.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demoBadge;

  /// No description provided for @demoDataNotice.
  ///
  /// In en, this message translates to:
  /// **'Simulated demo data'**
  String get demoDataNotice;

  /// No description provided for @assistantTalkToPerson112.
  ///
  /// In en, this message translates to:
  /// **'Talk to a person (112)'**
  String get assistantTalkToPerson112;

  /// No description provided for @assistantEmergency112.
  ///
  /// In en, this message translates to:
  /// **'Emergency: 112'**
  String get assistantEmergency112;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
