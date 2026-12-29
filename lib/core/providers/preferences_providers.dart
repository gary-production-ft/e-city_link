import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted onboarding completion state.
class OnboardingNotifier extends Notifier<bool> {
  static const String _key = 'onboarding_completed';
  Future<bool>? _loadFuture;

  @override
  bool build() {
    _loadFuture = _restore();
    return false;
  }

  Future<bool> ensureLoaded() => _loadFuture ??= _restore();

  Future<bool> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool completed = prefs.getBool(_key) ?? false;
    if (completed != state) {
      state = completed;
    }
    return completed;
  }

  Future<void> complete() async {
    state = true;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}

final NotifierProvider<OnboardingNotifier, bool> onboardingCompletedProvider =
    NotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

/// Persisted favorite route IDs.
class FavoriteRoutesNotifier extends Notifier<Set<String>> {
  static const String _key = 'favorite_route_ids';

  @override
  Set<String> build() {
    _restore();
    return const <String>{'101', '204A'};
  }

  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList(_key);
    if (saved != null) {
      state = saved.toSet();
    }
  }

  Future<void> toggle(String routeId) async {
    final Set<String> updated = Set<String>.from(state);
    if (!updated.add(routeId)) {
      updated.remove(routeId);
    }
    state = updated;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, updated.toList(growable: false));
  }
}

final NotifierProvider<FavoriteRoutesNotifier, Set<String>>
    favoriteRoutesProvider =
    NotifierProvider<FavoriteRoutesNotifier, Set<String>>(
  FavoriteRoutesNotifier.new,
);

/// Persisted favorite stop IDs.
class FavoriteStopsNotifier extends Notifier<Set<String>> {
  static const String _key = 'favorite_stop_ids';

  @override
  Set<String> build() {
    _restore();
    return const <String>{'cbs', 'college-road'};
  }

  Future<void> _restore() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? saved = prefs.getStringList(_key);
    if (saved != null) {
      state = saved.toSet();
    }
  }

  Future<void> toggle(String stopId) async {
    final Set<String> updated = Set<String>.from(state);
    if (!updated.add(stopId)) {
      updated.remove(stopId);
    }
    state = updated;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, updated.toList(growable: false));
  }
}

final NotifierProvider<FavoriteStopsNotifier, Set<String>>
    favoriteStopsProvider =
    NotifierProvider<FavoriteStopsNotifier, Set<String>>(
  FavoriteStopsNotifier.new,
);
