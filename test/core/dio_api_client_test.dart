import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:project_x/core/network/api_client.dart';
import 'package:project_x/core/network/api_error.dart';

class _Tokens implements TokenProvider {
  var current = 'tok-1';
  var refreshed = 'tok-2';
  int refreshCalls = 0;
  bool signedOut = false;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    if (signedOut) return null;
    if (forceRefresh) {
      refreshCalls++;
      current = refreshed;
    }
    return current;
  }
}

typedef _Setup = ({DioApiClient api, DioAdapter adapter, Dio dio, _Tokens tokens, List<int> logouts});

_Setup _make({bool signedOut = false}) {
  final dio = Dio();
  final adapter = DioAdapter(dio: dio, matcher: const FullHttpRequestMatcher());
  final tokens = _Tokens()..signedOut = signedOut;
  final logouts = <int>[];
  final api = DioApiClient(
    baseUrl: 'https://api.test/v1',
    tokens: tokens,
    onUnauthorized: () => logouts.add(1),
    dio: dio,
    retryDelay: (_) => Duration.zero,
    logging: false,
  );
  return (api: api, adapter: adapter, dio: dio, tokens: tokens, logouts: logouts);
}

Future<AppException> _fails(Future<Object?> f) async {
  try {
    await f;
  } on AppException catch (e) {
    return e;
  }
  fail('expected an AppException');
}

const _json = 'application/json';

/// The options a thrown DioException must carry: the client retries using them.
RequestOptions _opts(String method, String path) => RequestOptions(path: path, method: method);

Map<String, dynamic> _err(String code, String message, {Map<String, String>? fields}) => {
      'error': {'code': code, 'message': message, 'fields': ?fields},
    };

void main() {
  group('DioApiClient: success', () {
    test('timeouts are 10 s connect, 15 s receive', () {
      final s = _make();
      expect(s.dio.options.connectTimeout, const Duration(seconds: 10));
      expect(s.dio.options.receiveTimeout, const Duration(seconds: 15));
    });

    test('200 is parsed into T, and the Firebase token is attached', () async {
      final s = _make();
      s.adapter.onGet('/companies/INFY', (r) => r.reply(200, {'symbol': 'INFY'}),
          headers: {'Authorization': 'Bearer tok-1'});
      final symbol = await s.api.get<String>('/companies/INFY', parser: (j) => asJsonMap(j)['symbol'] as String);
      expect(symbol, 'INFY');
    });

    test('no Authorization header when signed out', () async {
      final s = _make(signedOut: true);
      s.adapter.onGet('/search', (r) => r.reply(200, {'results': []}), headers: {});
      expect(await s.api.get<Map<String, dynamic>>('/search', parser: asJsonMap), {'results': []});
    });

    test('query and JSON body are sent; post / put / patch / delete all work', () async {
      final s = _make();
      s.adapter
        ..onGet('/search', (r) => r.reply(200, {'ok': 1}), queryParameters: {'q': 'inf'})
        ..onPost('/alerts', (r) => r.reply(201, {'id': 'a1'}), data: {'symbol': 'INFY'})
        ..onPut('/watchlist/order', (r) => r.reply(200, {'ok': 1}), data: {'symbols': ['INFY']})
        ..onPatch('/alerts/a1', (r) => r.reply(200, {'ok': 1}), data: {'active': false})
        ..onDelete('/alerts/a1', (r) => r.reply(204, null));
      expect(await s.api.get('/search', query: {'q': 'inf'}, parser: asJsonMap), {'ok': 1});
      expect(await s.api.post('/alerts', body: {'symbol': 'INFY'}, parser: asJsonMap), {'id': 'a1'});
      expect(await s.api.put('/watchlist/order', body: {'symbols': ['INFY']}, parser: asJsonMap), {'ok': 1});
      expect(await s.api.patch('/alerts/a1', body: {'active': false}, parser: asJsonMap), {'ok': 1});
      await s.api.delete('/alerts/a1', parser: ignoreBody);
    });

    test('204 reaches the parser as null', () async {
      final s = _make();
      s.adapter.onDelete('/devices', (r) => r.reply(204, null));
      final got = await s.api.delete<Object?>('/devices', parser: (j) => j);
      expect(got, isNull);
    });
  });

  group('DioApiClient: every status maps to one AppError', () {
    Future<AppException> call(int status, {Map<String, dynamic>? body, Map<String, List<String>>? headers}) {
      final s = _make();
      s.adapter.onPost('/x', (r) {
        headers == null ? r.reply(status, body) : r.reply(status, body, headers: headers);
      });
      return _fails(s.api.post('/x', parser: ignoreBody));
    }

    test('400 → badRequest with the server message', () async {
      final e = await call(400, body: _err('BAD_REQUEST', 'Symbol is missing'));
      expect(e.error, AppError.badRequest);
      expect(e.message, 'Symbol is missing');
      expect(e.code, 'BAD_REQUEST');
      expect(e.userMessage, 'Symbol is missing');
    });

    test('403 → forbidden', () async => expect((await call(403)).error, AppError.forbidden));
    test('404 → notFound', () async {
      final e = await call(404, body: _err('NOT_FOUND', 'No company with symbol XYZ'));
      expect(e.error, AppError.notFound);
      expect(e.statusCode, 404);
    });
    test('408 → timeout', () async => expect((await call(408)).error, AppError.timeout));
    test('409 → conflict', () async => expect((await call(409, body: _err('CONFLICT', 'Already exists'))).error, AppError.conflict));

    test('422 → validation with field errors', () async {
      final e = await call(422, body: _err('VALIDATION', 'Check the form', fields: {'email': 'Not an email'}));
      expect(e.error, AppError.validation);
      expect(e.fieldErrors, {'email': 'Not an email'});
    });

    test('429 → rateLimited, with Retry-After', () async {
      final e = await call(429, headers: {'content-type': [_json], 'retry-after': ['30']});
      expect(e.error, AppError.rateLimited);
      expect(e.retryAfter, const Duration(seconds: 30));
      expect(e.userMessage, contains('30 seconds'));
    });

    test('500 / 502 / 504 → server', () async {
      for (final code in [500, 502, 504]) {
        expect((await call(code)).error, AppError.server, reason: '$code');
      }
    });

    test('503 → maintenance (data stale)', () async {
      final e = await call(503, body: _err('DATA_STALE', 'Vendor down'));
      expect(e.error, AppError.maintenance);
      expect(e.code, 'DATA_STALE');
    });

    test('a body that is not our error shape still maps by status', () async {
      final s = _make();
      s.adapter.onGet('/x', (r) => r.reply(404, '<html>nope</html>'));
      final e = await _fails(s.api.get('/x', parser: ignoreBody));
      expect(e.error, AppError.notFound);
      expect(e.message, isNull);
    });
  });

  group('DioApiClient: network failures', () {
    DioException boom(DioExceptionType t, RequestOptions o, [Object? inner]) =>
        DioException(requestOptions: o, type: t, error: inner);

    test('connect / send / receive timeouts → timeout', () async {
      for (final t in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        final s = _make();
        s.adapter.onPost('/x', (r) => r.throws(0, boom(t, _opts('POST', '/x'))));
        expect((await _fails(s.api.post('/x', parser: ignoreBody))).error, AppError.timeout, reason: '$t');
      }
    });

    test('no internet → offline', () async {
      final s = _make();
      s.adapter.onPost('/x', (r) => r.throws(0, boom(DioExceptionType.connectionError, _opts('POST', '/x'))));
      expect((await _fails(s.api.post('/x', parser: ignoreBody))).error, AppError.offline);
    });

    test('cancel → cancelled', () async {
      final s = _make();
      s.adapter.onGet('/search', (r) => r.reply(200, {'results': []}, delay: const Duration(milliseconds: 50)));
      final token = ApiCancelToken();
      final f = _fails(s.api.get('/search', parser: asJsonMap, cancelToken: token));
      token.cancel('newer query');
      expect((await f).error, AppError.cancelled);
      expect(token.isCancelled, isTrue);
    });

    test('invalid JSON → parse', () async {
      final s = _make();
      s.adapter.onGet('/x', (r) => r.throws(0, boom(DioExceptionType.unknown, _opts('GET', '/x'), const FormatException('bad'))));
      expect((await _fails(s.api.get('/x', parser: ignoreBody))).error, AppError.parse);
    });

    test('valid JSON of the wrong shape → parse', () async {
      final s = _make();
      s.adapter.onGet('/x', (r) => r.reply(200, [1, 2, 3]));
      expect((await _fails(s.api.get('/x', parser: asJsonMap))).error, AppError.parse);
    });
  });

  group('DioApiClient: 401 refresh', () {
    test('refreshes the token once and retries the request', () async {
      final s = _make();
      s.adapter
        ..onGet('/me', (r) => r.reply(401, _err('UNAUTHORIZED', 'Expired')), headers: {'Authorization': 'Bearer tok-1'})
        ..onGet('/me', (r) => r.reply(200, {'name': 'Sam'}), headers: {'Authorization': 'Bearer tok-2'});
      final me = await s.api.get<Map<String, dynamic>>('/me', parser: asJsonMap);
      expect(me['name'], 'Sam');
      expect(s.tokens.refreshCalls, 1);
      expect(s.logouts, isEmpty);
    });

    test('still 401 after the refresh → logs out and throws unauthorized', () async {
      final s = _make();
      s.adapter.onGet('/me', (r) => r.reply(401, _err('UNAUTHORIZED', 'Nope')));
      final e = await _fails(s.api.get('/me', parser: asJsonMap));
      expect(e.error, AppError.unauthorized);
      expect(s.tokens.refreshCalls, 1); // once, not in a loop
      expect(s.logouts, hasLength(1));
    });

    test('401 with no signed-in user → logs out straight away', () async {
      final s = _make(signedOut: true);
      s.adapter.onGet('/me', (r) => r.reply(401, null));
      final e = await _fails(s.api.get('/me', parser: asJsonMap));
      expect(e.error, AppError.unauthorized);
      expect(s.logouts, hasLength(1));
    });
  });

  group('DioApiClient: GET retries', () {
    test('a GET that times out twice then works succeeds', () async {
      final s = _seq([_timeout, _timeout, _ok({'ok': true})]);
      expect(await s.api.get('/companies/INFY', parser: asJsonMap), {'ok': true});
      expect(s.calls, 3);
    });

    test('a GET gives up after 2 retries (3 calls) with the mapped error', () async {
      final s = _seq([_status(500), _status(502), _status(504), _ok({})]);
      final e = await _fails(s.api.get('/x', parser: ignoreBody));
      expect(e.error, AppError.server);
      expect(s.calls, 3);
    });

    test('a 5xx then success is retried', () async {
      final s = _seq([_status(503), _ok({'ok': 1})]);
      expect(await s.api.get('/x', parser: asJsonMap), {'ok': 1});
      expect(s.calls, 2);
    });

    test('4xx is not retried', () async {
      final s = _seq([_status(404)]);
      await _fails(s.api.get('/x', parser: ignoreBody));
      expect(s.calls, 1);
    });

    test('offline is not retried', () async {
      final s = _seq([_offline]);
      expect((await _fails(s.api.get('/x', parser: ignoreBody))).error, AppError.offline);
      expect(s.calls, 1);
    });

    test('POST is never retried', () async {
      final s = _seq([_status(500), _ok({})]);
      await _fails(s.api.post('/alerts', parser: ignoreBody));
      expect(s.calls, 1);
    });

    test('a short 429 Retry-After is waited out', () async {
      final s = _seq([_status(429, retryAfter: 0), _ok({'ok': 1})]);
      expect(await s.api.get('/short', parser: asJsonMap), {'ok': 1});
      expect(s.calls, 2);
    });

    test('a long 429 Retry-After is surfaced, not waited out', () async {
      final s = _seq([_status(429, retryAfter: 60), _ok({})]);
      final e = await _fails(s.api.get('/long', parser: ignoreBody));
      expect(e.error, AppError.rateLimited);
      expect(e.retryAfter, const Duration(seconds: 60));
      expect(s.calls, 1);
    });
  });
}

// ---- a scripted server, for tests that need "fail, then succeed" -----------

typedef _Step = Object Function(RequestOptions o);

_Step _ok(Map<String, dynamic> body) =>
    (o) => ResponseBody.fromString(jsonEncode(body), 200, headers: {'content-type': [_json]});

_Step _status(int code, {int? retryAfter}) => (o) => ResponseBody.fromString(
      jsonEncode(_err('X', 'failed')),
      code,
      headers: {'content-type': [_json], 'retry-after': ?(retryAfter == null ? null : ['$retryAfter'])},
    );

Object _timeout(RequestOptions o) => DioException(requestOptions: o, type: DioExceptionType.receiveTimeout);
Object _offline(RequestOptions o) => DioException(requestOptions: o, type: DioExceptionType.connectionError);

class _Scripted implements HttpClientAdapter {
  _Scripted(this.steps);
  final List<_Step> steps;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    final step = steps[calls < steps.length ? calls : steps.length - 1];
    calls++;
    final r = step(o);
    if (r is DioException) throw r;
    return r as ResponseBody;
  }

  @override
  void close({bool force = false}) {}
}

class _SeqSetup {
  _SeqSetup(this.api, this._adapter);
  final DioApiClient api;
  final _Scripted _adapter;
  int get calls => _adapter.calls;
}

_SeqSetup _seq(List<_Step> steps) {
  final dio = Dio();
  final adapter = _Scripted(steps);
  dio.httpClientAdapter = adapter;
  final api = DioApiClient(
    baseUrl: 'https://api.test/v1',
    tokens: _Tokens(),
    onUnauthorized: () {},
    dio: dio,
    retryDelay: (_) => Duration.zero,
    logging: false,
  );
  return _SeqSetup(api, adapter);
}
