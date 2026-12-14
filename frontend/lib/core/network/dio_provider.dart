import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'interceptors/auth_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

part 'dio_provider.g.dart';

const _definedApiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// Base URL API. Bisa dioverride lewat
/// `--dart-define=API_BASE_URL=https://...` saat build/run.
String get _apiBaseUrl {
  if (_definedApiBaseUrl.isNotEmpty) {
    return _definedApiBaseUrl;
  }

  // Emulator Android tidak bisa mengakses localhost mesin host.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8080';
  }

  return 'http://localhost:8080';
}

BaseOptions _baseOptions() {
  return BaseOptions(
    baseUrl: _apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 15),
    headers: const {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );
}

/// Instance Dio utama. Access token disuntikkan lewat [AuthInterceptor].
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final dio = Dio(_baseOptions());

  dio.interceptors.addAll([
    AuthInterceptor(ref, dio),
    if (!const bool.fromEnvironment('dart.vm.product')) LoggingInterceptor(),
  ]);

  ref.onDispose(dio.close);
  return dio;
}

/// Dio tanpa interceptor auth, khusus untuk login/refresh agar tidak rekursif.
@Riverpod(keepAlive: true)
Dio authDio(Ref ref) {
  final dio = Dio(_baseOptions());

  if (!const bool.fromEnvironment('dart.vm.product')) {
    dio.interceptors.add(LoggingInterceptor());
  }

  ref.onDispose(dio.close);
  return dio;
}

/// Base URL aktif, dipakai UI untuk menampilkan konfigurasi koneksi.
@riverpod
String apiBaseUrl(Ref ref) {
  return _apiBaseUrl;
}
