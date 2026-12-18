import 'dart:developer' as dev;

import 'package:dio/dio.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/services/network_monitor.dart';
import 'package:greenhub/domain/services/session_storage.dart';

/// HTTP-клієнт до REST API на базі `dio`.
///
/// * `_OfflineInterceptor` без мережі одразу відхиляє запит (а не чекає
///   тайм-аут з'єднання) — офлайн-старт миттєвий;
/// * `_AuthInterceptor` додає `Authorization: Bearer <JWT>` до кожного запиту;
/// * журнал запитів пишеться через `dart:developer` (не `print`);
/// * [send] перетворює помилки `dio` на доменні [NetworkException] /
///   [ServerException], тож решта коду про `dio` не знає.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required ISessionStorage session,
    INetworkMonitor? network,
    HttpClientAdapter? adapter,
  }) : dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: const Duration(seconds: 5),
           receiveTimeout: const Duration(seconds: 8),
           contentType: Headers.jsonContentType,
         ),
       ) {
    if (adapter != null) dio.httpClientAdapter = adapter;
    dio.interceptors.addAll([
      if (network != null) _OfflineInterceptor(network),
      _AuthInterceptor(session),
      LogInterceptor(
        requestBody: true,
        logPrint: (o) => dev.log('$o', name: 'api'),
      ),
    ]);
  }

  final Dio dio;

  Future<T> send<T>(Future<Response<T>> Function(Dio dio) request) async {
    try {
      final response = await request(dio);
      return response.data as T;
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  static AppException _map(DioException e) {
    final response = e.response;
    if (response == null) return const NetworkException();
    final data = response.data;
    final message = data is Map && data['error'] is String
        ? data['error'] as String
        : 'Помилка сервера (${response.statusCode})';
    return ServerException(message, statusCode: response.statusCode ?? 0);
  }
}

class _OfflineInterceptor extends Interceptor {
  _OfflineInterceptor(this._network);

  final INetworkMonitor _network;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (await _network.isOnline()) return handler.next(options);
    handler.reject(
      DioException.connectionError(requestOptions: options, reason: 'offline'),
    );
  }
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._session);

  final ISessionStorage _session;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final session = await _session.read();
    if (session != null) {
      options.headers['Authorization'] = 'Bearer ${session.token}';
    }
    handler.next(options);
  }
}
