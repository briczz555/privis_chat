import 'package:dio/dio.dart';

sealed class NetworkException implements Exception {
  const NetworkException(this.message);
  final String message;
}

class NoConnectionException extends NetworkException {
  const NoConnectionException() : super('Tidak ada koneksi ke server.');
}

class TimeoutNetworkException extends NetworkException {
  const TimeoutNetworkException()
      : super('Permintaan ke server melebihi batas waktu.');
}

class ServerException extends NetworkException {
  const ServerException(this.statusCode, super.message);
  final int? statusCode;
}

class UnauthorizedException extends NetworkException {
  const UnauthorizedException([
    super.message = 'Sesi berakhir, silakan login kembali.',
  ]);
}

class UnknownNetworkException extends NetworkException {
  const UnknownNetworkException(super.message);
}

NetworkException mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionError:
      return const NoConnectionException();
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return const TimeoutNetworkException();
    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      final message = _serverMessage(e.response?.data);
      if (statusCode == 401) {
        return UnauthorizedException(
          message ?? 'Sesi berakhir, silakan login kembali.',
        );
      }
      return ServerException(
        statusCode,
        message ?? 'Terjadi kesalahan pada server.',
      );
    default:
      return UnknownNetworkException(
        e.message ?? 'Terjadi kesalahan jaringan.',
      );
  }
}

String? _serverMessage(dynamic data) {
  if (data is Map) {
    final error = data['error'];
    if (error is Map && error['message'] is String) {
      return error['message'] as String;
    }
    if (data['message'] is String) {
      return data['message'] as String;
    }
  }
  if (data is String && data.trim().isNotEmpty) {
    return data;
  }
  return null;
}
