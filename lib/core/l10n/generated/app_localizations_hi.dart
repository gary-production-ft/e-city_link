// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'नासिक ट्रांज़िट';

  @override
  String get brandTagline => 'स्मार्ट चलें. हरित चलें.';

  @override
  String get navHome => 'होम';

  @override
  String get navPlan => 'योजना';

  @override
  String get navLiveMap => 'लाइव मैप';

  @override
  String get navRoutes => 'रूट';

  @override
  String get navTickets => 'टिकट';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get actionRetry => 'पुनः प्रयास करें';

  @override
  String get actionCancel => 'रद्द करें';

  @override
  String get actionContinue => 'जारी रखें';

  @override
  String get actionSkip => 'छोड़ें';

  @override
  String get actionGetStarted => 'शुरू करें';

  @override
  String get actionSave => 'सहेजें';

  @override
  String get actionSearch => 'खोजें';

  @override
  String get actionViewAll => 'सभी देखें';

  @override
  String get actionOpenShowcase => 'डिज़ाइन सिस्टम शोकेस';

  @override
  String get statusOnTime => 'समय पर';

  @override
  String get statusDelayed => 'विलंबित';

  @override
  String get statusDisrupted => 'सेवा बाधित';

  @override
  String etaMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get etaLive => 'लाइव';

  @override
  String get etaScheduled => 'निर्धारित';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get languageChooseSubtitle =>
      'नासिक ट्रांज़िट के लिए अपनी पसंदीदा भाषा चुनें';

  @override
  String get languagePreviewLabel => 'लाइव पूर्वावलोकन';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMarathi => 'मराठी';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get themeTitle => 'थीम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get onboardingTitle1 => 'लाइव बस ट्रैकिंग';

  @override
  String get onboardingBody1 =>
      'सटीक आगमन समय के साथ नासिक के रूटों पर सिटीलिंक बसों को रियल-टाइम में देखें।';

  @override
  String get onboardingTitle2 => 'स्मार्ट यात्रा योजना';

  @override
  String get onboardingBody2 =>
      'नासिक रोड, सीबीएस, पंचवटी, कॉलेज रोड और सातपुर के बीच सबसे तेज़ रूट की तुलना करें।';

  @override
  String get onboardingTitle3 => 'ईवी के साथ हरित सफर';

  @override
  String get onboardingBody3 =>
      'जीरो-उत्सर्जन इलेक्ट्रिक बसों को आसानी से पहचानें और स्वच्छ यात्रा करें।';

  @override
  String get homeGreetingMorning => 'सुप्रभात, नासिक';

  @override
  String get homeGreetingAfternoon => 'नमस्कार, नासिक';

  @override
  String get homeGreetingEvening => 'शुभ संध्या, नासिक';

  @override
  String get homeSearchHint => 'कहाँ जाना है? रूट या स्टॉप खोजें';

  @override
  String get homeQuickPlan => 'यात्रा योजना';

  @override
  String get homeQuickRoutes => 'सभी रूट';

  @override
  String get homeQuickLiveMap => 'लाइव मैप';

  @override
  String get homeQuickAlerts => 'अलर्ट';

  @override
  String get homeNearbyStops => 'पास के स्टॉप';

  @override
  String get homeUpcomingBuses => 'आने वाली बसें';

  @override
  String get homeServiceAlerts => 'सेवा अलर्ट';

  @override
  String get routesTitle => 'रूट खोजें';

  @override
  String get routesSearchHint => 'रूट नंबर या क्षेत्र खोजें';

  @override
  String get routesFilterAll => 'सभी';

  @override
  String get routesFilterElectric => 'इलेक्ट्रिक';

  @override
  String get routesFilterFavourites => 'पसंदीदा';

  @override
  String get routesEmptyTitle => 'कोई रूट नहीं मिला';

  @override
  String get routesEmptyMessage => 'अपनी खोज बदलें या फ़िल्टर हटाएँ।';

  @override
  String get routeElectricBadge => 'इलेक्ट्रिक';

  @override
  String routeFrequency(int minutes) {
    return 'हर $minutes मिनट';
  }

  @override
  String routeFare(int fare) {
    return 'किराया ₹$fare';
  }

  @override
  String routeStopsCount(int count) {
    return '$count स्टॉप';
  }

  @override
  String get routeTrackLive => 'लाइव बस ट्रैक करें';

  @override
  String get liveNextStop => 'अगला स्टॉप';

  @override
  String get liveVehicleDetails => 'सत्यापित वाहन विवरण';

  @override
  String get liveVehicleNumber => 'वाहन नंबर';

  @override
  String get liveOperator => 'ऑपरेटर';

  @override
  String get liveOccupancy => 'क्षमता';

  @override
  String get liveAcStatus => 'एयर कंडीशन्ड';

  @override
  String get liveYes => 'हाँ';

  @override
  String get liveNo => 'सामान्य';

  @override
  String get liveRouteProgress => 'रूट प्रगति';

  @override
  String stopCodeLabel(String code) {
    return 'स्टॉप आईडी: $code';
  }

  @override
  String get stopRoutesServing => 'इस स्टॉप से गुजरने वाले रूट';

  @override
  String get stopLiveArrivals => 'लाइव और निर्धारित आगमन';

  @override
  String get stopAccessibility => 'स्टॉप सुविधाएँ';

  @override
  String get stopWheelchair => 'व्हीलचेयर सुलभ';

  @override
  String get stopShelter => 'छायादार शेल्टर';

  @override
  String get stopDigitalBoard => 'डिजिटल डिस्प्ले';

  @override
  String get plannerOriginLabel => 'कहाँ से';

  @override
  String get plannerOriginHint => 'शुरुआती स्टॉप (जैसे CBS)';

  @override
  String get plannerDestLabel => 'कहाँ तक';

  @override
  String get plannerDestHint => 'गंतव्य स्टॉप (जैसे College Road)';

  @override
  String get plannerSwap => 'शुरुआत और गंतव्य बदलें';

  @override
  String get plannerLeaveNow => 'अभी निकलें';

  @override
  String get plannerDepartAt => 'प्रस्थान समय';

  @override
  String get plannerFindRoutes => 'रूट खोजें';

  @override
  String get plannerItineraries => 'सुझाए गए यात्रा मार्ग';

  @override
  String get plannerTransfersNone => 'सीधी बस';

  @override
  String plannerTransfersCount(int count) {
    return '$count बदलाव';
  }

  @override
  String plannerWalkDuration(int minutes) {
    return '$minutes मिनट पैदल';
  }

  @override
  String plannerTotalDuration(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get plannerEmptyTitle => 'अपनी नासिक यात्रा की योजना बनाएँ';

  @override
  String get plannerEmptyMessage =>
      'रूट और लाइव समय देखने के लिए शुरुआती और गंतव्य स्टॉप दर्ज करें।';

  @override
  String get errorGenericTitle => 'कुछ गलत हो गया';

  @override
  String get errorGenericMessage => 'अभी ट्रांज़िट डेटा लोड नहीं हो सका।';

  @override
  String get ticketsMyTickets => 'मेरे टिकट';

  @override
  String get ticketsActiveTab => 'सक्रिय';

  @override
  String get ticketsHistoryTab => 'इतिहास';

  @override
  String get ticketsBuyNew => 'डिजिटल टिकट खरीदें';

  @override
  String get ticketsStatusActive => 'सक्रिय';

  @override
  String get ticketsStatusUsed => 'उपयोग किया गया';

  @override
  String get ticketsStatusExpired => 'समाप्त';

  @override
  String ticketsValidFor(String time) {
    return '$time तक वैध';
  }

  @override
  String ticketsPassengers(int count) {
    return '$count यात्री';
  }

  @override
  String get ticketsQrHint =>
      'बस में स्कैन करें • स्क्रीन ब्राइटनेस बढ़ा दी गई है';

  @override
  String get ticketsSelectRoute => 'रूट चुनें';

  @override
  String get ticketsPassengerCountLabel => 'यात्री संख्या';

  @override
  String get ticketsFareSummary => 'किराया सारांश';

  @override
  String get ticketsPaymentMethod => 'भुगतान विधि (मॉक)';

  @override
  String get ticketsPayUpi => 'यूपीआई (UPI)';

  @override
  String get ticketsPayCard => 'डेबिट / क्रेडिट कार्ड';

  @override
  String get ticketsPayWallet => 'ट्रांज़िट वॉलेट';

  @override
  String ticketsConfirmPay(int amount) {
    return 'पुष्टि करें और ₹$amount भुगतान करें';
  }

  @override
  String get ticketsPurchaseSuccess => 'टिकट जारी हो गया!';

  @override
  String get ticketsEmptyActive => 'कोई सक्रिय टिकट नहीं';

  @override
  String get ticketsEmptyActiveMessage =>
      'QR पास से यात्रा करने के लिए डिजिटल टिकट खरीदें।';

  @override
  String get profileTitle => 'यात्री प्रोफ़ाइल';

  @override
  String get profileSubtitle => 'नासिक सिटीलिंक यात्री';

  @override
  String get savedPlacesTitle => 'सहेजे गए स्थान';

  @override
  String get savedHome => 'घर';

  @override
  String get savedWork => 'कार्यालय';

  @override
  String get savedFavouritesTitle => 'पसंदीदा रूट और स्टॉप';

  @override
  String get a11yTitle => 'सुगम्यता (Accessibility)';

  @override
  String get a11yLargerText => 'बड़ा टेक्स्ट';

  @override
  String get a11yReducedMotion => 'कम एनिमेशन';

  @override
  String get a11yHighContrast => 'हाई-कॉन्ट्रास्ट मोड';

  @override
  String get notifTitle => 'सूचना प्राथमिकताएँ';

  @override
  String get notifArrivals => 'आगमन रिमाइंडर';

  @override
  String get notifArrivalsDesc => 'जब आपकी बस 5 मिनट दूर हो तो स्थानीय अलर्ट';

  @override
  String get notifDisruptions => 'सेवा व्यवधान';

  @override
  String get notifDisruptionsDesc =>
      'आपके रूट के लिए डायवर्जन और देरी की सूचना';

  @override
  String get notifElectric => 'इलेक्ट्रिक फ़्लीट अपडेट';

  @override
  String get notifElectricDesc => 'नासिक में नए ज़ीरो-उत्सर्जन रूट';

  @override
  String get notifPushNote =>
      'स्थानीय सूचनाएँ सक्रिय हैं। पुश नोटिफिकेशन के लिए बैकएंड दस्तावेज़ उपलब्ध है।';

  @override
  String get aboutTitle => 'परिचय और गोपनीयता';

  @override
  String aboutVersion(String version, String flavor) {
    return 'संस्करण $version ($flavor)';
  }

  @override
  String get privacyPlaceholder =>
      'आपकी यात्रा प्राथमिकताएँ आपके डिवाइस पर रहती हैं। कोई व्यक्तिगत डेटा साझा नहीं किया जाता।';

  @override
  String get offlineBannerText =>
      'ऑफ़लाइन मोड — अंतिम ज्ञात डेटा दिखाया जा रहा है';

  @override
  String get demoBadge => 'डेमो';

  @override
  String get demoDataNotice => 'सिम्युलेटेड डेमो डेटा';

  @override
  String get assistantTalkToPerson112 => 'व्यक्ति से बात करें (112)';

  @override
  String get assistantEmergency112 => 'आपातकालीन: 112';
}
