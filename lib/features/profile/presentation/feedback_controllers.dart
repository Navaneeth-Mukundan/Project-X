import '../../../core/auth/auth_service.dart';
import '../../../core/network/api_error.dart';
import '../../auth/presentation/auth_form_controller.dart';
import '../data/feedback_repository.dart';
import '../domain/feedback_kinds.dart';

/// Sends one message through [FeedbackRepository]; turns a failure into plain
/// words (and keeps what was typed, so nothing is lost).
abstract class _FeedbackFormController extends AuthFormController {
  bool sent = false;

  Future<bool> send(Future<void> Function() job) async {
    if (busy) return false;
    busy = true;
    error = null;
    changed();
    try {
      await job();
      sent = true;
      return true;
    } on AppException catch (e) {
      error = e.userMessage;
      return false;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      busy = false;
      changed();
    }
  }
}

/// Profile → Help → Contact support.
class ContactController extends _FeedbackFormController {
  ContactController(this._repo, this._auth, this._version);
  final FeedbackRepository _repo;
  final AuthService _auth;
  final Future<String> Function() _version;

  String message = '';
  String? messageError;

  String get replyTo => _auth.user?.email ?? '';

  void setMessage(String v) {
    message = v;
    messageError = null;
    changed();
  }

  Future<bool> submit() async {
    if (message.trim().length < 10) {
      messageError = 'Tell us a bit more (at least 10 characters)';
      changed();
      return false;
    }
    return send(() async => _repo.sendSupport(message: message.trim(), email: replyTo, appVersion: await _version()));
  }
}

/// Profile → Help → Report wrong data: symbol + screen + metric (+ a note).
class ReportDataController extends _FeedbackFormController {
  ReportDataController(this._repo, this._version, {String symbol = '', this.metric = ''})
      : symbol = symbol.toUpperCase();
  final FeedbackRepository _repo;
  final Future<String> Function() _version;

  String symbol;
  String metric;
  String note = '';
  ReportScreen screen = ReportScreen.company;
  String? symbolError, metricError;

  void setSymbol(String v) {
    symbol = v.trim().toUpperCase();
    symbolError = null;
    changed();
  }

  void setMetric(String v) {
    metric = v;
    metricError = null;
    changed();
  }

  void setNote(String v) => note = v;

  void pickScreen(ReportScreen s) {
    screen = s;
    changed();
  }

  Future<bool> submit() async {
    symbolError = symbol.isEmpty ? 'Enter the stock symbol, like INFY' : null;
    metricError = metric.trim().isEmpty ? 'Which number looks wrong? For example "PE ratio"' : null;
    if (symbolError != null || metricError != null) {
      changed();
      return false;
    }
    return send(() async => _repo.reportWrongData(
          symbol: symbol,
          screen: screen.label,
          metric: metric.trim(),
          note: note.trim(),
          appVersion: await _version(),
        ));
  }
}
