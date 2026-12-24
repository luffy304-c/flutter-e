import 'package:dio/dio.dart';

/// Настройки HTTP-клиента в одном месте: адрес, таймауты, пустой ответ.
Dio createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://date.nager.at/api/v3',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onResponse: (response, handler) {
        // 204 No Content: данных нет, и это не ошибка.
        if (response.statusCode == 204) response.data = null;
        handler.next(response);
      },
    ),
  );
  return dio;
}
