import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/domain/repositories/auth_repository.dart';
import '../errors/app_errors.dart';
import '../network/connectivity_service.dart';
import 'device_time_service.dart';
import 'rsa_service.dart';
import 'network_time_service.dart';
import 'rsa_signature_recovery_service.dart';

class QrPayloadService {
  QrPayloadService({
    required ConnectivityService connectivityService,
    required SharedPreferences prefs,
    required RsaService rsaService,
    required RsaSignatureRecoveryService rsaSignatureRecoveryService,
    required NetworkTimeService networkTimeService,
    required DeviceTimeService deviceTimeService,
    required AuthRepository authRepository,
  }) : _connectivityService = connectivityService,
       _prefs = prefs,
       _rsaService = rsaService,
       _rsaSignatureRecoveryService = rsaSignatureRecoveryService,
       _networkTimeService = networkTimeService,
       _deviceTimeService = deviceTimeService,
       _authRepository = authRepository;

  static const _userIdKey = 'user_id';
  static const _lastOnlineAtKey = 'last_online_at_unix';

  final ConnectivityService _connectivityService;
  final SharedPreferences _prefs;
  final RsaService _rsaService;
  final RsaSignatureRecoveryService _rsaSignatureRecoveryService;
  final NetworkTimeService _networkTimeService;
  final DeviceTimeService _deviceTimeService;
  final AuthRepository _authRepository;

  Future<String> generatePayload() async {
    final employeeId = _prefs.getInt(_userIdKey);
    if (employeeId == null) {
      throw const UnauthorizedError(
        'Сотрудник не найден в сессии. Войдите заново.',
      );
    }

    final isOnline = await _safeIsOnline();
    final unixTime = await _resolveTimeAndRefreshKeys(isOnline);
    final signature = await _rsaService.signUnixTimeBase64(unixTime);
    await _ensureSignatureRecoverable(
      signatureBase64: signature,
      expectedMessage: unixTime.toString(),
    );

    return '$employeeId|$signature';
  }

  Future<void> _ensureSignatureRecoverable({
    required String signatureBase64,
    required String expectedMessage,
  }) async {
    final publicKeyPem = await _rsaService.getPublicKeyPem();
    final recoveredBytes = _rsaSignatureRecoveryService.recoverMessageFromSignature(
      base64Signature: signatureBase64,
      publicKeyPem: publicKeyPem,
    );

    final recoveredMessage = utf8.decode(recoveredBytes);
    if (recoveredMessage != expectedMessage) {
      throw const ValidationError(
        'RSA подпись не прошла проверку восстановления сообщения.',
      );
    }
  }

  Future<int> _resolveTimeAndRefreshKeys(bool isOnline) async {
    if (isOnline) {
      try {
        await _touchLastOnlineNow();
        await _rsaService.ensureKeyPair();
        return await _networkTimeService.getInternetUnixSeconds();
      } on TimeoutException {
        return _resolveOfflineUnixSeconds();
      } on SocketException {
        return _resolveOfflineUnixSeconds();
      }
    }

    return _resolveOfflineUnixSeconds();
  }

  Future<int> _resolveOfflineUnixSeconds() async {
    if (Platform.isIOS) {
      throw const InternetSyncRequiredError(
        'На iOS для генерации QR офлайн требуется интернет для синхронизации времени.',
      );
    }

    final autoTimeEnabled = await _deviceTimeService.isAutoTimeEnabled();
    if (autoTimeEnabled != true) {
      throw const DeviceAutoTimeDisabledError(
        'Автоматическая дата и время отключены. Включите их в настройках устройства.',
      );
    }

    if (_isOfflineTooLong()) {
      await _authRepository.logout();
      throw const UnauthorizedError(
        'Нет подключения к интернету более 30 дней. Требуется повторный вход.',
      );
    }

    if (_rsaService.isKeyOlderThan(const Duration(days: 30))) {
      throw const ValidationError(
        'Ключ подписи старше 30 дней. Подключитесь к интернету для обновления.',
      );
    }

    return DateTime.now().millisecondsSinceEpoch ~/ 1000;
  }

  Future<bool> _safeIsOnline() async {
    try {
      return await _connectivityService.isOnline();
    } on TimeoutException {
      return false;
    } on SocketException {
      return false;
    }
  }

  Future<void> _touchLastOnlineNow() async {
    await _prefs.setInt(
      _lastOnlineAtKey,
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }

  bool _isOfflineTooLong() {
    final lastOnline = _prefs.getInt(_lastOnlineAtKey);
    if (lastOnline == null) {
      return true;
    }
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return (now - lastOnline) >= const Duration(days: 30).inSeconds;
  }
}
