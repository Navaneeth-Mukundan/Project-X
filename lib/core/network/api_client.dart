import 'dart:async';
import 'dart:io' show SocketException;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_error.dart';

// This is the only file in the app that imports dio. Everything else talks to
// the [ApiClient] interface below and only ever sees [AppException].

/// Turns the raw JSON of a response into [T]. Receives `null` for 204.
typedef Parser<T> = T Function(Object? json);

/// For responses that are a JSON object.
Map<String, dynamic> asJsonMap(Object? json) {
  if (json is Map<String, dynamic>) return json;
  throw const FormatException('Expected a JSON object');
}

/// For calls whose body we do not read (204, or fire and forget).
void ignoreBody(Object? json) {}

/// Lets a screen cancel a request it no longer needs (an older search).
class ApiCancelToken {
  final CancelToken _token = CancelToken();
  bool get isCancelled => _token.isCancelled;
  void cancel([String? reason]) {
    if (!_token.isCancelled) _token.cancel(reason);
  }
}

/// Supplies the Firebase ID token. Implemented by the auth service.
abstract class TokenProvider {
  /// The current ID token, or null when signed out.
  /// [forceRefresh] asks Firebase for a new one (used after a 401).
  Future<String?> idToken({bool forceRefresh = false});
}

/// What repositories know about the network. Paths and shapes follow
/// API_CONTRACT.md. Each call returns [T] or throws one [AppException].
abstract class ApiClient {
  Future<T> get<T>(String path,
      {Map<String, String>? query, required Parser<T> parser, ApiCancelToken? cancelToken});
  Future<T> post<T>(String path,
      {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken});
  Future<T> put<T>(String path,
      {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken});
  Future<T> patch<T>(String path,
      {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken});
  Future<T> delete<T>(String path,
      {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken});
}

/// The real client. Timeouts 10 s connect / 15 s receive. Attaches the
/// Firebase token; on 401 refreshes it once and retries, then calls
/// [onUnauthorized] (log out). Retries GETs twice with backoff on
/// timeout / 5xx / short 429. Logs only in debug builds.
class DioApiClient implements ApiClient {
  DioApiClient({
    required String baseUrl,
    required TokenProvider tokens,
    required void Function() onUnauthorized,
    Dio? dio,
    Duration Function(int attempt)? retryDelay,
    bool? logging,
  })  : _tokens = tokens,
        _onUnauthorized = onUnauthorized,
        _retryDelay = retryDelay ?? ((attempt) => Duration(milliseconds: 400 * (1 << attempt))),
        _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = connectTimeout
      ..receiveTimeout = receiveTimeout
      ..headers['Accept'] = 'application/json';
    _dio.interceptors
      ..add(_authInterceptor())
      ..add(_retryInterceptor());
    if (logging ?? kDebugMode) _dio.interceptors.add(_logInterceptor());
  }

  static const connectTimeout = Duration(seconds: 10);
  static const receiveTimeout = Duration(seconds: 15);
  static const maxGetRetries = 2;

  /// A 429 whose Retry-After is longer than this is not waited out silently:
  /// the error carries [AppException.retryAfter] for the UI instead.
  static const maxAutoRetryAfter = Duration(seconds: 5);

  final Dio _dio;
  final TokenProvider _tokens;
  final void Function() _onUnauthorized;
  final Duration Function(int attempt) _retryDelay;

  // ---- public API ---------------------------------------------------------

  @override
  Future<T> get<T>(String path,
          {Map<String, String>? query, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _send('GET', path, query: query, parser: parser, cancelToken: cancelToken);

  @override
  Future<T> post<T>(String path,
          {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _send('POST', path, query: query, body: body, parser: parser, cancelToken: cancelToken);

  @override
  Future<T> put<T>(String path,
          {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _send('PUT', path, query: query, body: body, parser: parser, cancelToken: cancelToken);

  @override
  Future<T> patch<T>(String path,
          {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _send('PATCH', path, query: query, body: body, parser: parser, cancelToken: cancelToken);

  @override
  Future<T> delete<T>(String path,
          {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _send('DELETE', path, query: query, body: body, parser: parser, cancelToken: cancelToken);

  Future<T> _send<T>(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    required Parser<T> parser,
    ApiCancelToken? cancelToken,
  }) async {
    final Response<Object?> res;
    try {
      res = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method),
        cancelToken: cancelToken?._token,
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (_) {
      throw const AppException(AppError.unknown);
    }
    try {
      // 204 (or an empty body) reaches the parser as null.
      return parser(res.statusCode == 204 || _isEmpty(res.data) ? null : res.data);
    } catch (_) {
      throw AppException(AppError.parse, null, res.statusCode);
    }
  }

  static bool _isEmpty(Object? d) => d == null || (d is String && d.isEmpty);

  // ---- interceptors -------------------------------------------------------

  Interceptor _authInterceptor() => InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.idToken();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onError: (err, handler) async {
          final req = err.requestOptions;
          if (err.response?.statusCode != 401) return handler.next(err);
          if (req.extra['refreshed'] == true) {
            // Second 401 in a row: the session is really over.
            _onUnauthorized();
            return handler.next(err);
          }
          final fresh = await _tokens.idToken(forceRefresh: true);
          if (fresh == null) {
            _onUnauthorized();
            return handler.next(err);
          }
          req.extra['refreshed'] = true;
          req.headers['Authorization'] = 'Bearer $fresh';
          try {
            handler.resolve(await _dio.fetch<Object?>(req));
          } on DioException catch (e) {
            handler.next(e);
          }
        },
      );

  Interceptor _retryInterceptor() => InterceptorsWrapper(
        onError: (err, handler) async {
          final req = err.requestOptions;
          final attempt = (req.extra['attempt'] as int?) ?? 0;
          final wait = req.method == 'GET' && attempt < maxGetRetries ? _retryWait(err, attempt) : null;
          if (wait == null) return handler.next(err);
          await Future<void>.delayed(wait);
          if (req.cancelToken?.isCancelled ?? false) return handler.next(err);
          req.extra['attempt'] = attempt + 1;
          try {
            handler.resolve(await _dio.fetch<Object?>(req));
          } on DioException catch (e) {
            handler.next(e);
          }
        },
      );

  /// How long to wait before retrying, or null if this failure is not retried.
  Duration? _retryWait(DioException err, int attempt) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return _retryDelay(attempt);
      case DioExceptionType.badResponse:
        final status = err.response?.statusCode ?? 0;
        if (status == 429) {
          final after = _retryAfter(err.response);
          return after != null && after <= maxAutoRetryAfter ? after : null;
        }
        return status >= 500 ? _retryDelay(attempt) : null;
      default:
        return null; // offline, cancelled, bad certificate: retrying will not help
    }
  }

  Interceptor _logInterceptor() => InterceptorsWrapper(
        onRequest: (o, h) {
          debugPrint('→ ${o.method} ${o.uri}'); // no headers: they hold the token
          h.next(o);
        },
        onResponse: (r, h) {
          debugPrint('← ${r.statusCode} ${r.requestOptions.method} ${r.requestOptions.uri}');
          h.next(r);
        },
        onError: (e, h) {
          debugPrint('✕ ${e.response?.statusCode ?? e.type.name} ${e.requestOptions.method} ${e.requestOptions.uri}');
          h.next(e);
        },
      );
}

/// Maps every dio failure to one [AppException]. Public so it can be tested.
AppException mapDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const AppException(AppError.timeout);
    case DioExceptionType.cancel:
      return const AppException(AppError.cancelled);
    case DioExceptionType.connectionError:
      return const AppException(AppError.offline);
    case DioExceptionType.badCertificate:
      return const AppException(AppError.unknown);
    case DioExceptionType.badResponse:
      return _fromResponse(e.response!);
    case DioExceptionType.unknown:
      final inner = e.error;
      if (inner is SocketException) return const AppException(AppError.offline);
      if (inner is FormatException) return const AppException(AppError.parse);
      return const AppException(AppError.unknown);
  }
}

AppException _fromResponse(Response<Object?> res) {
  final status = res.statusCode ?? 0;
  String? code, message;
  final fields = <String, String>{};
  final body = res.data;
  if (body is Map && body['error'] is Map) {
    final err = body['error'] as Map;
    code = err['code']?.toString();
    message = err['message']?.toString();
    final f = err['fields'];
    if (f is Map) f.forEach((k, v) => fields[k.toString()] = v.toString());
  }
  final kind = switch (status) {
    400 => AppError.badRequest,
    401 => AppError.unauthorized,
    403 => AppError.forbidden,
    404 => AppError.notFound,
    408 => AppError.timeout,
    409 => AppError.conflict,
    422 => AppError.validation,
    429 => AppError.rateLimited,
    503 => AppError.maintenance,
    >= 500 => AppError.server,
    _ => AppError.unknown,
  };
  return AppException(kind, message, status, code, fields, _retryAfter(res));
}

/// `Retry-After` in seconds (the HTTP-date form is not used by our backend).
Duration? _retryAfter(Response<Object?>? res) {
  final v = res?.headers.value('retry-after');
  final secs = v == null ? null : int.tryParse(v.trim());
  return secs == null ? null : Duration(seconds: secs);
}
