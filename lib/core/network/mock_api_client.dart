import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart' show rootBundle;
import 'api_client.dart';
import 'api_error.dart';

/// Serves `docs/mock/*.json` (company, search, home), a synthetic series for
/// charts and a fake `/session`, behind the same [ApiClient] interface the
/// real [DioApiClient] has. Behaviour knobs let the app show every screen
/// state during development. Step 7 swaps it for [DioApiClient].
class MockApiClient implements ApiClient {
  MockApiClient({this.latency = _noLatency, this.networkDown = _never});

  /// Read on every request, so toggles apply immediately.
  final Duration Function() latency;
  final bool Function() networkDown;

  static Duration _noLatency() => const Duration(milliseconds: 250);
  static bool _never() => false;

  /// What the fake backend has been told, so tests (and the gallery) can look.
  final devices = <String>[];
  final feedback = <Map<String, dynamic>>[];
  bool accountDeleted = false;
  Map<String, dynamic> _prefs = {
    'priceAlerts': true,
    'redFlags': true,
    'results': true,
    'updates': true,
    'quietFrom': null,
    'quietTo': null,
  };

  static final _company = RegExp(r'^/companies/([^/]+)$');
  static final _chart = RegExp(r'^/companies/([^/]+)/chart$');

  @override
  Future<T> get<T>(String path,
          {Map<String, String>? query, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _run('GET', path, query, null, parser, cancelToken);

  @override
  Future<T> post<T>(String path,
          {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _run('POST', path, query, body, parser, cancelToken);

  @override
  Future<T> put<T>(String path,
          {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _run('PUT', path, query, body, parser, cancelToken);

  @override
  Future<T> patch<T>(String path,
          {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _run('PATCH', path, query, body, parser, cancelToken);

  @override
  Future<T> delete<T>(String path,
          {Map<String, String>? query, Object? body, required Parser<T> parser, ApiCancelToken? cancelToken}) =>
      _run('DELETE', path, query, body, parser, cancelToken);

  Future<T> _run<T>(String method, String path, Map<String, String>? query, Object? body, Parser<T> parser,
      ApiCancelToken? cancel) async {
    await Future<void>.delayed(latency());
    if (cancel?.isCancelled ?? false) throw const AppException(AppError.cancelled);
    if (networkDown()) throw const AppException(AppError.offline);
    final json = await _route(method, path, query ?? const {}, body);
    try {
      return parser(json);
    } catch (_) {
      throw const AppException(AppError.parse);
    }
  }

  Future<Object?> _route(String method, String path, Map<String, String> query, Object? body) async {
    if (method == 'POST' && path == '/session') return _session(body);
    if (path == '/me') return _me(method, body);
    if (path == '/devices') return _devices(method, body);
    if (method == 'POST' && path == '/feedback') return _feedback(body);
    if (method != 'GET') throw const AppException(AppError.notFound);

    if (path == '/glossary') return _asset('glossary');

    if (path == '/home') return _asset('home');
    if (path == '/search') return _search(query['q'] ?? '');

    final chart = _chart.firstMatch(path);
    if (chart != null) return _chartFor(chart.group(1)!, query['range'] ?? '1Y');

    final co = _company.firstMatch(path);
    if (co != null) return _companyFor(co.group(1)!.toUpperCase());

    throw const AppException(AppError.notFound);
  }

  /// POST /session: "create or fetch the user" after a Firebase login.
  /// Body: `{ name?, email?, method?, isNewUser? }`. The mock has no database,
  /// so it echoes the caller back as a user with a stable id.
  Map<String, dynamic> _session(Object? body) {
    final b = body is Map ? body : const {};
    final email = (b['email'] as String?) ?? '';
    final name = (b['name'] as String?)?.trim();
    return {
      'user': {
        'id': 'u_${email.hashCode.abs()}',
        'firstName': (name == null || name.isEmpty) ? email.split('@').first : name.split(' ').first,
        'email': email,
        'method': (b['method'] as String?) ?? 'email',
        'createdAt': DateTime.utc(2026, 12, 20).toIso8601String(),
      },
      'isNewUser': b['isNewUser'] == true,
    };
  }

  /// GET / PATCH / DELETE `/me`. Only the notification prefs are kept.
  Object? _me(String method, Object? body) {
    switch (method) {
      case 'GET':
        return {'id': 'u_mock', 'prefs': _prefs};
      case 'PATCH':
        final p = body is Map ? body['prefs'] : null;
        if (p is Map) _prefs = {..._prefs, ...p.cast<String, dynamic>()};
        return {'id': 'u_mock', 'prefs': _prefs};
      case 'DELETE':
        accountDeleted = true;
        return null; // 204
    }
    throw const AppException(AppError.notFound);
  }

  /// POST / DELETE `/devices`: save or remove an FCM token.
  Object? _devices(String method, Object? body) {
    final token = body is Map ? body['token'] as String? : null;
    if (token == null || token.isEmpty) {
      throw const AppException(AppError.validation, 'Token is required', 422, 'VALIDATION', {'token': 'Required'});
    }
    if (method == 'POST') {
      if (!devices.contains(token)) devices.add(token);
      return null;
    }
    if (method == 'DELETE') {
      devices.remove(token);
      return null;
    }
    throw const AppException(AppError.notFound);
  }

  /// POST `/feedback`: a support message or a "wrong data" report.
  Object? _feedback(Object? body) {
    final b = body is Map ? body.cast<String, dynamic>() : const <String, dynamic>{};
    final msg = (b['message'] as String?)?.trim() ?? '';
    final kind = b['type'] as String?;
    if (kind != 'support' && kind != 'wrongData') {
      throw const AppException(AppError.badRequest, 'Unknown feedback type', 400, 'BAD_REQUEST');
    }
    if (kind == 'support' && msg.isEmpty) {
      throw const AppException(
          AppError.validation, 'Check the highlighted fields', 422, 'VALIDATION', {'message': 'Write a message'});
    }
    feedback.add(b);
    return {'id': 'f_${feedback.length}'};
  }

  Future<Map<String, dynamic>> _asset(String name) async =>
      jsonDecode(await rootBundle.loadString('docs/mock/$name.json')) as Map<String, dynamic>;

  Future<List<Map<String, dynamic>>> _companies() async =>
      ((await _asset('companies'))['companies'] as List).cast<Map<String, dynamic>>();

  /// Symbol matches first, then name matches. Case-insensitive.
  Future<Map<String, dynamic>> _search(String q) async {
    final t = q.trim().toLowerCase();
    if (t.isEmpty) return {'results': <Object>[]};
    final all = await _companies();
    bool sym(Map<String, dynamic> c) => (c['symbol'] as String).toLowerCase().startsWith(t);
    bool name(Map<String, dynamic> c) =>
        (c['name'] as String).toLowerCase().contains(t) || (c['symbol'] as String).toLowerCase().contains(t);
    final hits = [...all.where(sym), ...all.where((c) => !sym(c) && name(c))];
    return {
      'results': [
        for (final c in hits)
          {'symbol': c['symbol'], 'name': c['name'], 'exchange': c['exchange'], 'sector': c['sector']},
      ],
    };
  }

  /// A company with its own mock file is served as-is. Any other company in
  /// companies.json gets the INFY sample re-labelled, so every search result
  /// opens a working (clearly fake) screen.
  Future<Map<String, dynamic>> _companyFor(String symbol) async {
    if (symbol == 'BOOM') throw const AppException(AppError.server, 'mock 500');
    try {
      return await _asset(symbol);
    } on FlutterError {
      final match = (await _companies()).where((c) => c['symbol'] == symbol);
      if (match.isEmpty) throw AppException(AppError.notFound, 'No company with symbol $symbol');
      final c = match.first;
      final j = await _asset('INFY');
      j['symbol'] = c['symbol'];
      j['name'] = c['name'];
      j['sector'] = c['sector'];
      j['capSize'] = c['capSize'];
      j['whyMoved'] = {
        ...(j['whyMoved'] as Map<String, dynamic>),
        'say': 'Sample data: a made-up reason this stock moved today.',
      };
      j['about'] = {
        ...(j['about'] as Map<String, dynamic>),
        'say': 'A fake sample company for testing the app. Its numbers are made up.',
      };
      return j;
    }
  }

  // Anchor matches the INFY mock quote's asOf so labels line up.
  static final _now = DateTime.utc(2026, 12, 19, 10, 15);
  static const _price = 1842.6;

  Map<String, dynamic> _chartFor(String symbol, String range) {
    final (n, step) = switch (range) {
      '1D' => (75, const Duration(minutes: 5)),
      '1W' => (35, const Duration(hours: 3)),
      '1M' => (22, const Duration(days: 1)),
      '5Y' => (260, const Duration(days: 7)),
      _ => (250, const Duration(days: 1)),
    };
    final rnd = Random(Object.hash(symbol, range));
    final vol = switch (range) { '1D' => 0.0008, '1W' => 0.003, '1M' => 0.008, '5Y' => 0.025, _ => 0.012 };
    // Walk backwards from today's price so the series ends exactly on it.
    final closes = <double>[_price];
    for (var i = 1; i < n; i++) {
      closes.add(closes.last * (1 - (rnd.nextDouble() - 0.46) * vol * 2));
    }
    final ordered = closes.reversed.toList();
    final points = [
      for (var i = 0; i < n; i++)
        {
          't': _now.subtract(step * (n - 1 - i)).toIso8601String(),
          'c': double.parse(ordered[i].toStringAsFixed(2)),
        },
    ];
    final pct = (ordered.last - ordered.first) / ordered.first * 100;
    return {
      'symbol': symbol,
      'range': range,
      'interval': step.inDays >= 1 ? '${step.inDays}d' : '${step.inMinutes}m',
      'points': points,
      'changePct': double.parse(pct.toStringAsFixed(2)),
      'status': pct > 0 ? 'good' : pct < 0 ? 'bad' : 'neutral',
      'source': 'NSE',
      'asOf': _now.toIso8601String(),
    };
  }
}
