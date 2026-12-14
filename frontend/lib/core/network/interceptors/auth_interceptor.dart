import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._ref);

  // ignore: unused_field
  final Ref _ref;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // TODO: ambil token dari provider auth, contoh:
    // final token = _ref.read(authTokenProvider);
    // if (token != null) {
    //   options.headers['Authorization'] = 'Bearer $token';
    // }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // TODO: kalau err.response?.statusCode == 401, trigger refresh token /
    // logout lewat provider auth di sini.
    handler.next(err);
  }
}
