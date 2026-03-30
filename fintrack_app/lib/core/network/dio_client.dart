import 'package:dio/dio.dart';
import 'auth_interceptor.dart';

/// Base URL — swap for staging/production via build flavors
const String _kBaseUrl = 'http://10.0.2.2:8000'; // Android emulator → localhost

Dio createDioClient(AuthInterceptor authInterceptor) {
  final dio = Dio(
    BaseOptions(
      baseUrl: _kBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.addAll([
    authInterceptor,
    LogInterceptor(
      requestBody: false,
      responseBody: false,
      logPrint: (o) => null, // suppress in prod; replace with logger in dev
    ),
  ]);

  return dio;
}
