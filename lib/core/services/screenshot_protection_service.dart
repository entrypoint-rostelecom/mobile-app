import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';

class ScreenshotProtectionService {
  Future<void> setEnabled(bool enabled) async {
    if (!Platform.isAndroid) {
      return;
    }

    try {
      if (enabled) {
        await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
      } else {
        await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
      }
    } on MissingPluginException {
      // Plugin may be unavailable until full restart or on unsupported build target.
      return;
    }
  }
}
