import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_exceptions.dart';
import 'config.dart';

class TokenRefresher {
  final Future<void> Function() refresh;
  final Future<void> Function() onFail;
  TokenRefresher({required this.refresh, required this.onFail});
}

Dio buildDio({
  String? Function()? tokenProvider,
  TokenRefresher? tokenRefresher,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = tokenProvider?.call();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        final status = response.statusCode ?? 0;
        if (kDebugMode) {
          debugPrint('[API] ${response.requestOptions.method} '
              '${response.requestOptions.uri} → $status');
        }
        if (status >= 400) {
          return handler.reject(
            DioException(
              requestOptions: response.requestOptions,
              response: response,
              type: DioExceptionType.badResponse,
              error: mapHttpError(status, response.data),
            ),
            true,
          );
        }
        return handler.next(response);
      },
      onError: (error, handler) async {
        if (kDebugMode) {
          debugPrint('[API] сбой ${error.requestOptions.uri}: ${error.type}');
        }

        final status = error.response?.statusCode;
        final path = error.requestOptions.path;

        // Обновление токена при 401, кроме запросов к /auth/
        if (status == 401 && !path.contains('/auth/') && tokenRefresher != null) {
          try {
            await tokenRefresher.refresh();
            final token = tokenProvider?.call();
            final options = error.requestOptions;
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            final response = await dio.fetch(options);
            return handler.resolve(response);
          } catch (_) {
            await tokenRefresher.onFail();
            return handler.reject(error);
          }
        }

        // Повтор для GET при сетевом сбое
        final method = error.requestOptions.method.toUpperCase();
        final isRead = method == 'GET';
        final isNetwork = error.type == DioExceptionType.connectionError ||
            error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout;

        if (isRead && isNetwork) {
          final attempt = (error.requestOptions.extra['retry'] as int? ?? 0) + 1;
          if (attempt <= 3) {
            final delayMs = 500 * (1 << (attempt - 1));
            await Future<void>.delayed(Duration(milliseconds: delayMs));
            final options = error.requestOptions;
            options.extra['retry'] = attempt;
            try {
              final clone = await dio.fetch(options);
              return handler.resolve(clone);
            } on DioException catch (e) {
              return handler.next(e);
            }
          }
        }

        return handler.next(error);
      },
    ),
  );

  return dio;
}