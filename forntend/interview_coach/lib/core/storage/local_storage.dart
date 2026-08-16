import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  final SharedPreferences _prefs;
  LocalStorage(this._prefs);

  static const _kOnboardingSeen = 'onboarding_seen';

  bool get hasSeenOnboarding => _prefs.getBool(_kOnboardingSeen) ?? false;

  Future<void> setOnboardingSeen() =>
      _prefs.setBool(_kOnboardingSeen, true);

  Future<void> clear() => _prefs.clear();
}