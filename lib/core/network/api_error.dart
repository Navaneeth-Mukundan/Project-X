/// Errors the UI understands. Never show raw exceptions or codes to users.
enum AppError { network, unauthorized, notFound, rateLimited, dataStale, server, unknown }

class AppException implements Exception {
  const AppException(this.error, [this.message]);
  final AppError error;
  final String? message;

  /// Maps the contract's HTTP status codes (API_CONTRACT.md → Errors).
  factory AppException.fromStatus(int status, [String? message]) => AppException(
        switch (status) {
          401 => AppError.unauthorized,
          404 => AppError.notFound,
          429 => AppError.rateLimited,
          503 => AppError.dataStale,
          >= 500 => AppError.server,
          _ => AppError.unknown,
        },
        message,
      );

  /// Plain-words message for ErrorState.
  String get userMessage => switch (error) {
        AppError.network => "Can't reach the server. Check your connection.",
        AppError.notFound => 'We could not find that.',
        AppError.rateLimited => 'Too many requests. Wait a moment and try again.',
        AppError.dataStale => 'Our data source is having a problem. Try again soon.',
        AppError.unauthorized => 'Please sign in again.',
        AppError.server || AppError.unknown => 'Something went wrong. Please try again.',
      };

  @override
  String toString() => 'AppException($error, $message)';
}
