import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import '../errors/failures.dart';

class DioClient {
  DioClient({Dio? dio}) : _dio = dio ?? Dio() {
    final config = AppConfig.instance;
    _dio.options = BaseOptions(
      connectTimeout: Duration(seconds: config.networkTimeoutSeconds),
      receiveTimeout: Duration(seconds: config.networkTimeoutSeconds),
      sendTimeout: Duration(seconds: config.networkTimeoutSeconds),
      headers: {
        'Accept': '*/*',
        'User-Agent': config.nominatimUserAgent,
      },
    );
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: false,
        logPrint: (o) => debugPrint('[HTTP] $o'),
      ));
    }
  }

  final Dio _dio;

  Dio get dio => _dio;

  Failure mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 429) return const RateLimitedFailure();
        if (status == 404) {
          return const Failure(message: 'Risorsa non trovata', type: FailureType.notFound);
        }
        return NetworkFailure(message: 'Errore server ($status)', cause: e);
      default:
        return NetworkFailure(message: e.message ?? 'Errore di rete', cause: e);
    }
  }
}
