import 'package:flutter/services.dart';

class DeviceTimeService {
  DeviceTimeService();

  static const MethodChannel _channel = MethodChannel('rt_entry_point/device_time');

  Future<bool?> isAutoTimeEnabled() async {
    return _channel.invokeMethod<bool>('isAutoTimeEnabled');
  }

  Future<bool> openDateTimeSettings() async {
    final opened = await _channel.invokeMethod<bool>('openDateTimeSettings');
    return opened ?? false;
  }
}