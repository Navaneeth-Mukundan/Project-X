/// Every failure the UI can see. Repositories and controllers only ever catch
/// an [AppException]; raw dio, socket or Firebase errors never leave `core/`.
enum AppError {
  /// No internet (or the server cannot be reached at all).
  offline,

  /// Connect, send or receive timed out (also HTTP 408).
  timeout,

  /// The request was cancelled on purpose (e.g. an older search).
  cancelled,

  /// 400. The server's own message is in [AppException.message].
  badRequest,

  /// 401, after one token refresh + retry. The app logs the user out.
  unauthorized,

  /// 403.
  forbidden,

  /// 404.
  notFound,

  /// 409.
  conflict,

  /// 422. Per-field messages are in [AppException.fieldErrors].
  validation,

  /// 429. [AppException.retryAfter] says when to try again.
  rateLimited,

  /// 500 / 502 / 504 (and any other 5xx).
  server,

  /// 503: maintenance, or our data vendor is down (DATA_STALE).
  maintenance,

  /// The response was not valid JSON, or not the shape we expected.
  parse,

  unknown,
}

class AppException implements Exception {
  const AppException(
    this.error, [
    this.message,
    this.statusCode,
    this.code,
    this.fieldErrors = const {},
    this.retryAfter,
  ]);

  /// Any thrown object as an [AppException] (anything unexpected is `unknown`).
  factory AppException.from(Object? e) => e is AppException ? e : const AppException(AppError.unknown);

  final AppError error;

  /// The server's `error.message`, when it sent one.
  final String? message;
  final int? statusCode;

  /// The server's `error.code`, e.g. `NOT_FOUND`.
  final String? code;

  /// 422 only: field name → what is wrong with it.
  final Map<String, String> fieldErrors;

  /// 429 / 503: from the `Retry-After` header.
  final Duration? retryAfter;

  /// Plain-words message for ErrorState and snackbars. Never a code or a stack.
  String get userMessage => switch (error) {
        AppError.offline => "Can't reach the server. Check your connection.",
        AppError.timeout => 'This is taking too long. Please try again.',
        AppError.cancelled => '',
        AppError.badRequest || AppError.conflict || AppError.validation =>
          (message != null && message!.isNotEmpty) ? message! : 'That did not work. Please check and try again.',
        AppError.unauthorized => 'Please sign in again.',
        AppError.forbidden => "You don't have access to that.",
        AppError.notFound => 'We could not find that.',
        AppError.rateLimited => retryAfter == null
            ? 'Too many requests. Wait a moment and try again.'
            : 'Too many requests. Try again in ${retryAfter!.inSeconds < 1 ? 1 : retryAfter!.inSeconds} seconds.',
        AppError.maintenance => 'Our data source is having a problem. Try again soon.',
        AppError.server || AppError.parse || AppError.unknown => 'Something went wrong. Please try again.',
      };

  @override
  String toString() => 'AppException($error, status: $statusCode, code: $code, message: $message)';
}
