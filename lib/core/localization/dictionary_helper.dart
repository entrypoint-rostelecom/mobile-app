import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

extension DictionaryHelper on BuildContext {
  String tl(String key) {
    return AppLocalizations.of(this).tr(key);
  }
}
