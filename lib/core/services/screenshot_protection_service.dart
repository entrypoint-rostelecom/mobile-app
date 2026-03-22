import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_windowmanager/flutter_windowmanager.dart';

class ScreenshotProtectionService {
  Future<void> enable() async {
    if (!Platform.isAndroid) {
      return;
    }

    try {
      await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
    } on MissingPluginException {
      // Plugin may be unavailable until full restart or on unsupported build target.
      return;
    }
  }
}
