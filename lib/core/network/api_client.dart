// ignore_for_file: unused_import

import 'package:dio/dio.dart';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../storage/secure_storage.dart';

class ApiClient {
  late final Dio dio;

  // Fallback to hosted production backend API when .env BACKEND_URL is absent
  static const String fallbackBaseUrl = 'https://api.smart.transit.dilshandk.dev';

  static String get baseUrl {
    try {
      final envUrl = dotenv.env['BACKEND_URL'];
      if (envUrl != null && envUrl.isNotEmpty) {
        return envUrl;
      }
    } catch (_) {}
    return fallbackBaseUrl;
  }

  ApiClient() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ));

    // Request & Response Interceptors
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final accessToken = await SecureStorage.getAccessToken();
        if (accessToken != null) {
          options.headers['Authorization'] = 'Bearer $accessToken';
        }
        return handler.next(options);
      },
      onError: (DioException error, handler) async {
        // If error is 401 Unauthorized, try to refresh tokens
        if (error.response?.statusCode == 401) {
          final refreshToken = await SecureStorage.getRefreshToken();
          if (refreshToken != null) {
            try {
              // Create a clean Dio instance to avoid circular interceptor calls
              final refreshDio = Dio(BaseOptions(baseUrl: baseUrl));
              final response = await refreshDio.post(
                '/auth/driver/refresh',
                data: {'refreshToken': refreshToken},
                options: Options(headers: {
                  'Authorization': 'Bearer ${await SecureStorage.getAccessToken()}',
                }),
              );

              if (response.statusCode == 200 || response.statusCode == 201) {
                final newAccess = response.data['accessToken'] as String;
                final newRefresh = response.data['refreshToken'] as String;
                await SecureStorage.saveTokens(accessToken: newAccess, refreshToken: newRefresh);

                // Update original request headers and retry
                error.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
                final retryResponse = await dio.fetch(error.requestOptions);
                return handler.resolve(retryResponse);
              }
            } catch (e) {
              // If refresh token call fails, log out completely
              await SecureStorage.clearTokens();
            }
          }
        }
        return handler.next(error);
      },
    ));
  }
}
