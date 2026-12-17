import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported application locales: English, Marathi, Hindi.
abstract final class AppLocales {
  static const Locale en = Locale('en');
  static const Locale mr = Locale('mr');
  static const Locale hi = Locale('hi');

  static const List<Locale> supported = <Locale>[en, mr, hi];
}

/// Controls and persists the active [Locale] via Riverpod + SharedPreferences.
class LocaleNotifier extends Notifier<Locale> {
  static const String _key = 'selected_locale_code';

  @override
  Locale build() {
    _restore();
    return AppLocales.en;
  }

  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? code = prefs.getString(_key);
    if (code != null) {
      final Locale restored = Locale(code);
      if (AppLocales.supported.contains(restored) && restored != state) {
        state = restored;
      }
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (!AppLocales.supported.contains(locale)) return;
    state = locale;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }
}

final NotifierProvider<LocaleNotifier, Locale> localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
