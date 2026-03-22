import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/secure_storage_service.dart';
import 'dio_interceptor.dart';

class ApiClient {
  ApiClient({
    required SharedPreferences prefs,
    required SecureStorageService secureStorageService,
  }) : _prefs = prefs,
       _secureStorageService = secureStorageService {
    _cookieJar = CookieJar();
    _dio = Dio(
      BaseOptions(
        baseUrl: _prefs.getString(_hostKey) ?? baseUrl,
        responseType: ResponseType.json,
        headers: _networkHeaders,
      ),
    );
    _dio.interceptors.add(CookieManager(_cookieJar));
    _dio.interceptors.add(
      DioInterceptor(secureStorageService: _secureStorageService),
    );
    _addLoggingInterceptor();
  }

  //static const baseUrl = 'http://192.168.31.206:8000';
 static const baseUrl = 'http://194.113.106.44:8000';

  static const _hostKey = 'USR_HOST';
  static const _pilotHostKey = 'PILOT_HOST';
  static const _nodeKey = 'USR_NODE';

  static const _networkHeaders = {
    'Accept': 'application/json',
    'content-type': 'application/json; charset=UTF-8',
  };

  final SharedPreferences _prefs;
  final SecureStorageService _secureStorageService;
  late final Dio _dio;
  late CookieJar _cookieJar;

  bool _isInitialized = false;
  String? _jwtToken;
  String? _node;

  Future<void> initializeCookieJar() async {
    if (_isInitialized) {
      return;
    }
    _jwtToken = await _secureStorageService.getJwtToken();
    _node = _prefs.getString(_nodeKey);
    _isInitialized = true;
  }

  Future<void> setJWTToken(String jwtToken) async {
    _jwtToken = jwtToken;
    await _secureStorageService.setJwtToken(jwtToken);
  }

  Future<void> resetJWTToken() async {
    _jwtToken = null;
    await _secureStorageService.clearJwtToken();
  }

  Future<void> setUserNode(String node) async {
    _node = node;
    await _prefs.setString(_nodeKey, node);
  }

  Future<void> resetUserNode() async {
    _node = null;
    await _prefs.remove(_nodeKey);
  }

  Future<void> setHost(String url) async {
    _dio.options.baseUrl = url;
    await _prefs.setString(_hostKey, url);
  }

  Future<void> resetToBaseUrl() async {
    _dio.options.baseUrl = baseUrl;
    await _prefs.remove(_hostKey);
  }

  Future<void> setPilotHost(String url) async {
    await _prefs.setString(_pilotHostKey, url);
  }

  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? query,
    Options? options,
    bool isPilotRequest = false,
  }) async {
   
    final url = _buildUrl(path: path, isPilotRequest: isPilotRequest);
    return _dio.post(
      url,
      data: data,
      queryParameters: _modifyQueryWithPilotNode(query, isPilotRequest),
      options: _applyPilotHeaders(options, isPilotRequest),
    );
  }

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    Options? options,
    bool isPilotRequest = false,
  }) async {
   
    final url = _buildUrl(path: path, isPilotRequest: isPilotRequest);
    return _dio.get(
      url,
      queryParameters: _modifyQueryWithPilotNode(query, isPilotRequest),
      options: _applyPilotHeaders(options, isPilotRequest),
    );
  }

  String _buildUrl({required String path, required bool isPilotRequest}) {
    if (!isPilotRequest) {
      return path;
    }
    final host = _prefs.getString(_pilotHostKey);
    return host!.endsWith('/') ? '$host$path' : '$host/$path';
  }

  Map<String, dynamic>? _modifyQueryWithPilotNode(
    Map<String, dynamic>? query,
    bool isPilotRequest,
  ) {
    if (!isPilotRequest) {
      return query;
    }
    if (_node == null) {
      return query;
    }
    return {...?query, 'node': _node};
  }

  Options? _applyPilotHeaders(Options? options, bool isPilotRequest) {
    if (!isPilotRequest) {
      return options;
    }
    final headers = <String, dynamic>{
      ...?options?.headers,
      'PTM-App': '1',
      if (_jwtToken?.isNotEmpty ?? false) 'Authorization': 'Bearer $_jwtToken',
    };
    return (options ?? Options()).copyWith(headers: headers);
  }

  void _addLoggingInterceptor() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (kDebugMode) {
            debugPrint('REQ ${options.method} ${options.uri} data: ${options.data}');
          }
          handler.next(options);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            debugPrint('ERR ${error.requestOptions.uri}: ${error.message}');
          }
          handler.next(error);
        },
      ),
    );
  }
}
