import 'package:flutter/foundation.dart';
import '../../../core/auth/auth_service.dart';

/// Shared by every auth form: a busy flag and one human error line.
abstract class AuthFormController extends ChangeNotifier {
  bool busy = false;
  String? error;
  AuthFailure? failure;
  bool _disposed = false;

  @protected
  bool get disposed => _disposed;

  /// Runs [job]; returns true if it finished. A cancelled sign-in is silent.
  @protected
  Future<bool> run(Future<void> Function() job) async {
    if (busy) return false;
    busy = true;
    error = null;
    failure = null;
    notifyListeners();
    try {
      await job();
      return true;
    } on AuthException catch (e) {
      failure = e.kind;
      if (e.kind != AuthFailure.cancelled) error = e.message;
      return false;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @protected
  void changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
