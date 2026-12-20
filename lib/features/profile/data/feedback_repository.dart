import '../../../core/network/api_client.dart';

/// `POST /feedback`: a support message or a "report wrong data" note.
class FeedbackRepository {
  FeedbackRepository(this._api);
  final ApiClient _api;

  Future<void> sendSupport({required String message, required String email, required String appVersion}) =>
      _api.post<void>(
        '/feedback',
        body: {'type': 'support', 'message': message, 'email': email, 'appVersion': appVersion},
        parser: ignoreBody,
      );

  Future<void> reportWrongData({
    required String symbol,
    required String screen,
    required String metric,
    String note = '',
    required String appVersion,
  }) =>
      _api.post<void>(
        '/feedback',
        body: {
          'type': 'wrongData',
          'symbol': symbol,
          'screen': screen,
          'metric': metric,
          'message': note,
          'appVersion': appVersion,
        },
        parser: ignoreBody,
      );
}
