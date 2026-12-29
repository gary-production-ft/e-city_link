// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appName => 'नाशिक ट्रान्झिट';

  @override
  String get brandTagline => 'स्मार्ट प्रवास. हरित प्रवास.';

  @override
  String get navHome => 'मुख्यपृष्ठ';

  @override
  String get navPlan => 'प्रवास नियोजन';

  @override
  String get navLiveMap => 'थेट नकाशा';

  @override
  String get navRoutes => 'मार्ग';

  @override
  String get navTickets => 'तिकिटे';

  @override
  String get navSettings => 'सेटिंग्ज';

  @override
  String get actionRetry => 'पुन्हा प्रयत्न करा';

  @override
  String get actionCancel => 'रद्द करा';

  @override
  String get actionContinue => 'पुढे जा';

  @override
  String get actionSkip => 'वगळा';

  @override
  String get actionGetStarted => 'सुरू करा';

  @override
  String get actionSave => 'जतन करा';

  @override
  String get actionSearch => 'शोधा';

  @override
  String get actionViewAll => 'सर्व पहा';

  @override
  String get actionOpenShowcase => 'डिझाइन सिस्टीम शोकेस';

  @override
  String get statusOnTime => 'वेळेवर';

  @override
  String get statusDelayed => 'उशीर';

  @override
  String get statusDisrupted => 'सेवा विस्कळीत';

  @override
  String etaMinutes(int minutes) {
    return '$minutes मिनिटे';
  }

  @override
  String get etaLive => 'थेट';

  @override
  String get etaScheduled => 'नियोजित';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get languageChooseSubtitle =>
      'नाशिक ट्रान्झिटसाठी तुमची पसंतीची भाषा निवडा';

  @override
  String get languagePreviewLabel => 'थेट पूर्वावलोकन';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMarathi => 'मराठी';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get themeTitle => 'दिसावट';

  @override
  String get themeSystem => 'सिस्टीम';

  @override
  String get themeLight => 'प्रकाश';

  @override
  String get themeDark => 'गडद';

  @override
  String get onboardingTitle1 => 'थेट बस ट्रॅकिंग';

  @override
  String get onboardingBody1 =>
      'अचूक आगमनाच्या वेळेसह नाशिकमधील सिटीलिंक बसेसचा थेट मागोवा घ्या.';

  @override
  String get onboardingTitle2 => 'स्मार्ट प्रवास नियोजन';

  @override
  String get onboardingBody2 =>
      'नाशिक रोड, सीबीएस, पंचवटी, कॉलेज रोड आणि सातपूर दरम्यानचे मार्ग सहज शोधा.';

  @override
  String get onboardingTitle3 => 'ईव्हीसह हरित प्रवास';

  @override
  String get onboardingBody3 =>
      'प्रदूषणमुक्त इलेक्ट्रिक बसेस सहज ओळखा आणि गोदावरी परिसरात स्वच्छ प्रवास करा.';

  @override
  String get homeGreetingMorning => 'सुप्रभात, नाशिक';

  @override
  String get homeGreetingAfternoon => 'शुभ दुपार, नाशिक';

  @override
  String get homeGreetingEvening => 'शुभ संध्याकाळ, नाशिक';

  @override
  String get homeSearchHint => 'कुठे जायचे आहे? मार्ग किंवा थांबा शोधा';

  @override
  String get homeQuickPlan => 'प्रवास नियोजन';

  @override
  String get homeQuickRoutes => 'सर्व मार्ग';

  @override
  String get homeQuickLiveMap => 'थेट नकाशा';

  @override
  String get homeQuickAlerts => 'सूचना';

  @override
  String get homeNearbyStops => 'जवळचे थांबे';

  @override
  String get homeUpcomingBuses => 'येणाऱ्या बसेस';

  @override
  String get homeServiceAlerts => 'सेवा सूचना';

  @override
  String get routesTitle => 'मार्ग शोध';

  @override
  String get routesSearchHint => 'मार्ग क्रमांक किंवा परिसर शोधा';

  @override
  String get routesFilterAll => 'सर्व';

  @override
  String get routesFilterElectric => 'इलेक्ट्रिक';

  @override
  String get routesFilterFavourites => 'आवडते';

  @override
  String get routesEmptyTitle => 'कोणतेही मार्ग सापडले नाहीत';

  @override
  String get routesEmptyMessage => 'कृपया शोध बदला किंवा फिल्टर साफ करा.';

  @override
  String get routeElectricBadge => 'इलेक्ट्रिक';

  @override
  String routeFrequency(int minutes) {
    return 'दर $minutes मिनिटांनी';
  }

  @override
  String routeFare(int fare) {
    return 'भाडे ₹$fare';
  }

  @override
  String routeStopsCount(int count) {
    return '$count थांबे';
  }

  @override
  String get routeTrackLive => 'थेट बस पहा';

  @override
  String get liveNextStop => 'पुढील थांबा';

  @override
  String get liveVehicleDetails => 'प्रमाणित वाहन तपशील';

  @override
  String get liveVehicleNumber => 'वाहन क्रमांक';

  @override
  String get liveOperator => 'ऑपरेटर';

  @override
  String get liveOccupancy => 'प्रवासी क्षमता';

  @override
  String get liveAcStatus => 'वातानुकूलित';

  @override
  String get liveYes => 'होय';

  @override
  String get liveNo => 'साधी';

  @override
  String get liveRouteProgress => 'मार्गाची प्रगती';

  @override
  String stopCodeLabel(String code) {
    return 'थांबा आयडी: $code';
  }

  @override
  String get stopRoutesServing => 'या थांब्यावरून जाणारे मार्ग';

  @override
  String get stopLiveArrivals => 'थेट व नियोजित वेळापत्रक';

  @override
  String get stopAccessibility => 'थांबा सुविधा';

  @override
  String get stopWheelchair => 'व्हीलचेअर सुलभ';

  @override
  String get stopShelter => 'निवारा शेड';

  @override
  String get stopDigitalBoard => 'डिजिटल फलक';

  @override
  String get plannerOriginLabel => 'कुठून';

  @override
  String get plannerOriginHint => 'सुरुवातीचा थांबा (उदा. CBS)';

  @override
  String get plannerDestLabel => 'कुठे';

  @override
  String get plannerDestHint => 'अंतिम थांबा (उदा. College Road)';

  @override
  String get plannerSwap => 'सुरुवात आणि गंतव्य बदला';

  @override
  String get plannerLeaveNow => 'आत्ता निघा';

  @override
  String get plannerDepartAt => 'निघण्याची वेळ';

  @override
  String get plannerFindRoutes => 'मार्ग शोधा';

  @override
  String get plannerItineraries => 'सुचवलेले प्रवास मार्ग';

  @override
  String get plannerTransfersNone => 'थेट बस';

  @override
  String plannerTransfersCount(int count) {
    return '$count अदलाबदल';
  }

  @override
  String plannerWalkDuration(int minutes) {
    return '$minutes मिनिटे चालणे';
  }

  @override
  String plannerTotalDuration(int minutes) {
    return '$minutes मिनिटे';
  }

  @override
  String get plannerEmptyTitle => 'तुमचा नाशिक प्रवास नियोजित करा';

  @override
  String get plannerEmptyMessage =>
      'मार्ग आणि थेट वेळा पाहण्यासाठी सुरुवात आणि अंतिम थांबा निवडा.';

  @override
  String get errorGenericTitle => 'काहीतरी चुकले';

  @override
  String get errorGenericMessage => 'सध्या वाहतूक माहिती लोड करता आली नाही.';

  @override
  String get ticketsMyTickets => 'माझी तिकिटे';

  @override
  String get ticketsActiveTab => 'सक्रिय';

  @override
  String get ticketsHistoryTab => 'इतिहास';

  @override
  String get ticketsBuyNew => 'डिजिटल तिकीट खरेदी करा';

  @override
  String get ticketsStatusActive => 'सक्रिय';

  @override
  String get ticketsStatusUsed => 'वापरलेले';

  @override
  String get ticketsStatusExpired => 'कालबाह्य';

  @override
  String ticketsValidFor(String time) {
    return '$time पर्यंत वैध';
  }

  @override
  String ticketsPassengers(int count) {
    return '$count प्रवासी';
  }

  @override
  String get ticketsQrHint =>
      'बसमध्ये स्कॅन करा • स्क्रीन ब्राइटनेस वाढवला आहे';

  @override
  String get ticketsSelectRoute => 'मार्ग निवडा';

  @override
  String get ticketsPassengerCountLabel => 'प्रवासी संख्या';

  @override
  String get ticketsFareSummary => 'भाडे तपशील';

  @override
  String get ticketsPaymentMethod => 'पेमेंट पद्धत (मॉक)';

  @override
  String get ticketsPayUpi => 'यूपीआय (UPI)';

  @override
  String get ticketsPayCard => 'डेबिट / क्रेडिट कार्ड';

  @override
  String get ticketsPayWallet => 'ट्रान्झिट वॉलेट';

  @override
  String ticketsConfirmPay(int amount) {
    return 'निश्चित करा आणि ₹$amount भरा';
  }

  @override
  String get ticketsPurchaseSuccess => 'तिकीट जारी झाले!';

  @override
  String get ticketsEmptyActive => 'कोणतेही सक्रिय तिकीट नाही';

  @override
  String get ticketsEmptyActiveMessage =>
      'QR पाससह प्रवास करण्यासाठी डिजिटल तिकीट खरेदी करा.';

  @override
  String get profileTitle => 'प्रवासी प्रोफाइल';

  @override
  String get profileSubtitle => 'नाशिक सिटीलिंक प्रवासी';

  @override
  String get savedPlacesTitle => 'जतन केलेली ठिकाणे';

  @override
  String get savedHome => 'घर';

  @override
  String get savedWork => 'काम';

  @override
  String get savedFavouritesTitle => 'आवडते मार्ग व थांबे';

  @override
  String get a11yTitle => 'सुलभता (Accessibility)';

  @override
  String get a11yLargerText => 'मोठा मजकूर';

  @override
  String get a11yReducedMotion => 'कमी अ‍ॅनिमेशन';

  @override
  String get a11yHighContrast => 'उच्च कॉन्ट्रास्ट मोड';

  @override
  String get notifTitle => 'सूचना प्राधान्ये';

  @override
  String get notifArrivals => 'आगमन स्मरणपत्रे';

  @override
  String get notifArrivalsDesc => 'तुमची बस ५ मिनिटे दूर असताना स्थानिक सूचना';

  @override
  String get notifDisruptions => 'सेवा व्यत्यय';

  @override
  String get notifDisruptionsDesc => 'मार्गातील बदल आणि विलंबाच्या सूचना';

  @override
  String get notifElectric => 'इलेक्ट्रिक बस अपडेट्स';

  @override
  String get notifElectricDesc => 'नाशिकमधील नवीन प्रदूषणमुक्त मार्ग';

  @override
  String get notifPushNote =>
      'स्थानिक सूचना सक्रिय आहेत. पुश नोटिफिकेशनसाठी बॅकएंड दस्तऐवजीकरण उपलब्ध आहे.';

  @override
  String get aboutTitle => 'माहिती आणि गोपनीयता';

  @override
  String aboutVersion(String version, String flavor) {
    return 'आवृत्ती $version ($flavor)';
  }

  @override
  String get privacyPlaceholder =>
      'तुमची प्रवास प्राधान्ये तुमच्या डिव्हाइसवरच राहतात. कोणतीही वैयक्तिक माहिती विकली जात नाही.';

  @override
  String get offlineBannerText => 'ऑफलाइन मोड — शेवटचा उपलब्ध डेटा दर्शवत आहे';

  @override
  String get demoBadge => 'डेमो';

  @override
  String get demoDataNotice => 'सिम्युलेटेड डेमो डेटा';

  @override
  String get assistantTalkToPerson112 => 'व्यक्तीशी बोला (112)';

  @override
  String get assistantEmergency112 => 'आपत्कालीन: 112';
}
