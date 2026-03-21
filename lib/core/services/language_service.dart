import 'package:shared_preferences/shared_preferences.dart';

class LanguageService {
  LanguageService(this._prefs);

  static const _languageKey = 'app_language';
  final SharedPreferences _prefs;

  Future<String> getLanguage() async {
    return _prefs.getString(_languageKey) ?? 'ru';
  }

  Future<void> setLanguage(String languageCode) async {
    await _prefs.setString(_languageKey, languageCode);
  }
}
