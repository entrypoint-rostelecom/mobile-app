import 'package:dio/dio.dart';

import '../services/secure_storage_service.dart';
import '../services/unauthorized_event_bus.dart';

class DioInterceptor extends Interceptor {
  DioInterceptor({required SecureStorageService secureStorageService})
    : _secureStorageService = secureStorageService;

  final SecureStorageService _secureStorageService;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorageService.getJwtToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      UnauthorizedEventBus.instance.fire();
    }
    handler.next(err);
  }
}
