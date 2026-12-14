import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../session/session_bridge.dart';

/// Menyuntikkan access token dan melakukan refresh sekali saat menerima 401.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._ref, this._dio);

  final Ref _ref;
  final Dio _dio;

  static const _retriedKey = 'auth_retried';

  bool _isAuthEndpoint(String path) {
    return path.endsWith('/auth/login') || path.endsWith('/auth/refresh');
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final bridge = _ref.read(sessionBridgeProvider);
    final token = bridge.accessToken;

    if (token != null && token.isNotEmpty && !_isAuthEndpoint(options.path)) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _handleError(err, handler);
  }

  Future<void> _handleError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final bridge = _ref.read(sessionBridgeProvider);

    final shouldRefresh = err.response?.statusCode == 401 &&
        !_isAuthEndpoint(request.path) &&
        request.extra[_retriedKey] != true &&
        bridge.canRefresh;

    if (!shouldRefresh) {
      handler.next(err);
      return;
    }

    final token = await bridge.refreshAccessToken();
    if (token == null) {
      handler.next(err);
      return;
    }

    request.extra[_retriedKey] = true;
    request.headers['Authorization'] = 'Bearer $token';

    try {
      final response = await _dio.fetch(request);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}
