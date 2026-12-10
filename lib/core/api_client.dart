import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_exceptions.dart';
import 'config.dart';

Dio buildDio({String? Function()? tokenProvider}) {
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
        if (token != null) {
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

        // Повтор только для чтения (GET), при сетевом сбое или таймауте.
        // POST/PUT/DELETE не повторяем — иначе можно создать дубликат.
        final method = error.requestOptions.method.toUpperCase();
        final isRead = method == 'GET';
        final isNetwork = error.type == DioExceptionType.connectionError ||
            error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout;

        if (isRead && isNetwork) {
          final attempt = (error.requestOptions.extra['retry'] as int? ?? 0) + 1;
          if (attempt <= 3) {
            final delayMs = 500 * (1 << (attempt - 1)); // 500, 1000, 2000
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