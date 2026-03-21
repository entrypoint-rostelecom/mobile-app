import 'package:shared_preferences/shared_preferences.dart';

class OnboardingService {
  OnboardingService(this._prefs);

  static const _onboardingSeenKey = 'onboarding_seen';

  final SharedPreferences _prefs;

  bool isSeen() => _prefs.getBool(_onboardingSeenKey) ?? false;

  Future<void> markSeen() async {
    await _prefs.setBool(_onboardingSeenKey, true);
  }
}
