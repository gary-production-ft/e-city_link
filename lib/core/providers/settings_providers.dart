import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccessibilitySettings {
  const AccessibilitySettings({
    this.largerText = false,
    this.reducedMotion = false,
    this.highContrast = false,
  });

  final bool largerText;
  final bool reducedMotion;
  final bool highContrast;

  AccessibilitySettings copyWith({
    bool? largerText,
    bool? reducedMotion,
    bool? highContrast,
  }) {
    return AccessibilitySettings(
      largerText: largerText ?? this.largerText,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      highContrast: highContrast ?? this.highContrast,
    );
  }
}

class AccessibilityNotifier extends Notifier<AccessibilitySettings> {
  static const String _kLargerText = 'a11y_larger_text';
  static const String _kReducedMotion = 'a11y_reduced_motion';
  static const String _kHighContrast = 'a11y_high_contrast';

  @override
  AccessibilitySettings build() {
    _restore();
    return const AccessibilitySettings();
  }

  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    state = AccessibilitySettings(
      largerText: prefs.getBool(_kLargerText) ?? false,
      reducedMotion: prefs.getBool(_kReducedMotion) ?? false,
      highContrast: prefs.getBool(_kHighContrast) ?? false,
    );
  }

  Future<void> setLargerText(bool value) async {
    state = state.copyWith(largerText: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLargerText, value);
  }

  Future<void> setReducedMotion(bool value) async {
    state = state.copyWith(reducedMotion: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kReducedMotion, value);
  }

  Future<void> setHighContrast(bool value) async {
    state = state.copyWith(highContrast: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kHighContrast, value);
  }
}

final NotifierProvider<AccessibilityNotifier, AccessibilitySettings>
    accessibilityProvider =
    NotifierProvider<AccessibilityNotifier, AccessibilitySettings>(
  AccessibilityNotifier.new,
);

class NotificationSettings {
  const NotificationSettings({
    this.arrivalReminders = true,
    this.serviceDisruptions = true,
    this.electricFleetUpdates = false,
  });

  final bool arrivalReminders;
  final bool serviceDisruptions;
  final bool electricFleetUpdates;

  NotificationSettings copyWith({
    bool? arrivalReminders,
    bool? serviceDisruptions,
    bool? electricFleetUpdates,
  }) {
    return NotificationSettings(
      arrivalReminders: arrivalReminders ?? this.arrivalReminders,
      serviceDisruptions: serviceDisruptions ?? this.serviceDisruptions,
      electricFleetUpdates: electricFleetUpdates ?? this.electricFleetUpdates,
    );
  }
}

class NotificationSettingsNotifier extends Notifier<NotificationSettings> {
  static const String _kArrivals = 'notif_arrivals';
  static const String _kDisruptions = 'notif_disruptions';
  static const String _kElectric = 'notif_electric';

  @override
  NotificationSettings build() {
    _restore();
    return const NotificationSettings();
  }

  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    state = NotificationSettings(
      arrivalReminders: prefs.getBool(_kArrivals) ?? true,
      serviceDisruptions: prefs.getBool(_kDisruptions) ?? true,
      electricFleetUpdates: prefs.getBool(_kElectric) ?? false,
    );
  }

  Future<void> setArrivalReminders(bool value) async {
    state = state.copyWith(arrivalReminders: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kArrivals, value);
  }

  Future<void> setServiceDisruptions(bool value) async {
    state = state.copyWith(serviceDisruptions: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDisruptions, value);
  }

  Future<void> setElectricFleetUpdates(bool value) async {
    state = state.copyWith(electricFleetUpdates: value);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kElectric, value);
  }
}

final NotifierProvider<NotificationSettingsNotifier, NotificationSettings>
    notificationSettingsProvider =
    NotifierProvider<NotificationSettingsNotifier, NotificationSettings>(
  NotificationSettingsNotifier.new,
);

class SavedPlaces {
  const SavedPlaces({
    this.homeStopName = 'CBS (Central Bus Stand)',
    this.workStopName = 'College Road',
  });

  final String homeStopName;
  final String workStopName;

  SavedPlaces copyWith({String? homeStopName, String? workStopName}) {
    return SavedPlaces(
      homeStopName: homeStopName ?? this.homeStopName,
      workStopName: workStopName ?? this.workStopName,
    );
  }
}

class SavedPlacesNotifier extends Notifier<SavedPlaces> {
  static const String _kHome = 'saved_place_home';
  static const String _kWork = 'saved_place_work';

  @override
  SavedPlaces build() {
    _restore();
    return const SavedPlaces();
  }

  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    state = SavedPlaces(
      homeStopName: prefs.getString(_kHome) ?? 'CBS (Central Bus Stand)',
      workStopName: prefs.getString(_kWork) ?? 'College Road',
    );
  }

  Future<void> setHome(String stopName) async {
    state = state.copyWith(homeStopName: stopName);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kHome, stopName);
  }

  Future<void> setWork(String stopName) async {
    state = state.copyWith(workStopName: stopName);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kWork, stopName);
  }
}

final NotifierProvider<SavedPlacesNotifier, SavedPlaces> savedPlacesProvider =
    NotifierProvider<SavedPlacesNotifier, SavedPlaces>(SavedPlacesNotifier.new);

/// Simulates offline/cached mode banner toggle for graceful offline UX.
class OfflineBannerNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOffline(bool value) => state = value;
}

final NotifierProvider<OfflineBannerNotifier, bool> offlineModeProvider =
    NotifierProvider<OfflineBannerNotifier, bool>(OfflineBannerNotifier.new);
