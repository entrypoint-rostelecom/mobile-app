import 'package:ntp/ntp.dart';

class NetworkTimeService {
  const NetworkTimeService();

  Future<int> getInternetUnixSeconds() async {
    final now = await NTP.now(timeout: const Duration(seconds: 5));
    return now.millisecondsSinceEpoch ~/ 1000;
  }
}
