import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/errors/app_errors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required ApiClient apiClient,
    required SharedPreferences prefs,
    required SecureStorageService secureStorageService,
  }) : _apiClient = apiClient,
       _prefs = prefs,
       _secureStorageService = secureStorageService;

  static const _loginKey = 'user_login';
  static const _userIdKey = 'user_id';
  static const _fullNameKey = 'user_full_name';
  static const _keyCreatedAtKey = 'ed25519_created_at_unix';
  static const _rsaKeyCreatedAtKey = 'rsa_created_at_unix';
  static const _lastOnlineAtKey = 'last_online_at_unix';
  static const _lastKeySyncAtKey = 'last_key_sync_at_unix';

  final ApiClient _apiClient;
  final SharedPreferences _prefs;
  final SecureStorageService _secureStorageService;

  @override
  Future<UserEntity> login({
    required String login,
    required String password,
  }) async {
    final normalizedLogin = login.trim().toLowerCase();
    final normalizedPassword = password.trim();

    if (normalizedLogin.isEmpty || normalizedPassword.isEmpty) {
      throw const ValidationError('Логин и пароль обязательны');
    }

    try {
      final response = await _apiClient.post(
        ApiEndpoints.authLogin,
        data: {'login': normalizedLogin, 'password': normalizedPassword},
        options: Options(contentType: Headers.jsonContentType),
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const ValidationError('Некорректный формат ответа авторизации');
      }

      final success = _readBool(data['success']) ?? false;
      if (!success) {
        throw const UnauthorizedError('Неверные учетные данные');
      }

      final user = UserEntity.fromLoginJson(data, normalizedLogin);
      if (user.accessToken.isEmpty) {
        throw const UnauthorizedError('Пустой токен доступа');
      }

      if (user.id == null) {
        throw const ValidationError('Не удалось определить id сотрудника');
      }

      await _apiClient.setJWTToken(user.accessToken);

      await _secureStorageService.setJwtToken(user.accessToken);
      await _secureStorageService.setPassword(normalizedPassword);
      await _prefs.setString(_loginKey, user.login);
      if (user.id != null) {
        await _prefs.setInt(_userIdKey, user.id!);
      } else {
        await _prefs.remove(_userIdKey);
      }
      if (user.fullName?.isNotEmpty == true) {
        await _prefs.setString(_fullNameKey, user.fullName!);
      } else {
        await _prefs.remove(_fullNameKey);
      }
      return user;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw const NetworkError('Для входа требуется интернет-соединение');
      }

      final statusCode = e.response?.statusCode;
      final responseData = e.response?.data;
      if (statusCode == 401) {
        throw UnauthorizedError(
          _extractApiErrorMessage(responseData) ?? 'Неверные учетные данные',
        );
      }
      if (statusCode == 422) {
        throw ValidationError(
          _extractApiErrorMessage(responseData) ??
              'Некорректные данные для входа',
        );
      }

      throw NetworkError(
        _extractApiErrorMessage(responseData) ?? 'Ошибка сети при авторизации',
      );
    }
  }

  @override
  Future<UserEntity?> restoreSession() async {
    final savedLogin = _prefs.getString(_loginKey)?.trim().toLowerCase();
    final savedPassword = await _secureStorageService.getPassword();
    if (savedLogin == null ||
        savedLogin.isEmpty ||
        savedPassword == null ||
        savedPassword.isEmpty) {
      return null;
    }

    return getSavedUser();
  }

  @override
  Future<void> syncPublicKey({
    required int employeeId,
    required String publicKey,
  }) async {
    await _apiClient.post(
      ApiEndpoints.userSyncKeys,
      data: {'pubkey': publicKey},
      options: Options(contentType: Headers.jsonContentType),
    );
  }

  @override
  Future<UserEntity?> getSavedUser() async {
    final token = await _secureStorageService.getJwtToken();
    final login = _prefs.getString(_loginKey);
    final password = await _secureStorageService.getPassword();
    if (login == null ||
        login.isEmpty ||
        password == null ||
        password.isEmpty) {
      return null;
    }

    final userId = _prefs.getInt(_userIdKey);
    final fullName = _prefs.getString(_fullNameKey);
    if (token != null && token.isNotEmpty) {
      await _apiClient.setJWTToken(token);
    }
    return UserEntity(
      id: userId,
      fullName: fullName,
      login: login,
      accessToken: token ?? '',
    );
  }

  @override
  Future<void> logout() async {
    try {
      await _apiClient.post(
        ApiEndpoints.authLogout,
        options: Options(contentType: Headers.jsonContentType),
      );
    } catch (_) {
      // Always clear local session even if backend logout fails.
    }

    await _secureStorageService.clearJwtToken();
    await _secureStorageService.clearPassword();
    await _prefs.remove(_loginKey);
    await _prefs.remove(_userIdKey);
    await _prefs.remove(_fullNameKey);
    await _secureStorageService.clearPrivateKey();
    await _secureStorageService.clearPublicKey();
    await _secureStorageService.clearRsaPrivateKeyPem();
    await _secureStorageService.clearRsaPublicKeyPem();
    await _prefs.remove(_keyCreatedAtKey);
    await _prefs.remove(_rsaKeyCreatedAtKey);
    await _prefs.remove(_lastOnlineAtKey);
    await _prefs.remove(_lastKeySyncAtKey);
    await _apiClient.resetJWTToken();
  }

  bool? _readBool(Object? value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') {
        return true;
      }
      if (normalized == 'false' || normalized == '0') {
        return false;
      }
    }
    return null;
  }

  String? _extractApiErrorMessage(Object? payload) {
    if (payload is Map<String, dynamic>) {
      final message = payload['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }

      final detail = payload['detail'];
      if (detail is String && detail.trim().isNotEmpty) {
        return detail.trim();
      }
      if (detail is List) {
        for (final item in detail) {
          if (item is Map<String, dynamic>) {
            final msg = item['msg'];
            if (msg is String && msg.trim().isNotEmpty) {
              return msg.trim();
            }
          } else if (item is String && item.trim().isNotEmpty) {
            return item.trim();
          }
        }
      }
      if (detail is Map<String, dynamic>) {
        final msg = detail['msg'];
        if (msg is String && msg.trim().isNotEmpty) {
          return msg.trim();
        }
      }
    }

    if (payload is String && payload.trim().isNotEmpty) {
      return payload.trim();
    }

    return null;
  }
}
