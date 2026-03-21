import 'package:flutter/widgets.dart';

class AppAssets {
  const AppAssets._();

  static const logoHorizontalRu = 'assets/images/logo_horiz_ru.png';
  static const logoHorizontalEn = 'assets/images/logo_horiz_en.png';

  static String horizontalLogoForLocale(Locale locale) {
    return locale.languageCode.toLowerCase() == 'en'
        ? logoHorizontalEn
        : logoHorizontalRu;
  }
}
