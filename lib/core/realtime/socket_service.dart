import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../shared/models/company.dart';
import '../../shared/models/metric.dart';
import '../network/api_client.dart' show TokenProvider;
import '../utils/formatters.dart';

/// A price push for one stock (`quote:update`). Every number is a [Metric].
class QuoteUpdate {
  const QuoteUpdate(this.symbol, this.quote);
  final String symbol;
  final Quote quote;

  factory QuoteUpdate.fromJson(Map<String, dynamic> json) => QuoteUpdate(
        (json['symbol'] as String).toUpperCase(),
        Quote.fromJson(json['quote'] as Map<String, dynamic>),
      );
}

enum SocketStatus { disconnected, connecting, connected }

/// The one realtime connection. HTTP stays the source of truth; this only
/// pushes updates. Controllers listen; screens never touch it.
abstract class SocketService {
  ValueListenable<SocketStatus> get status;

  /// `quote:update` for every joined symbol.
  Stream<QuoteUpdate> get quotes;

  /// `alert:fired` and `flag:new` payloads, raw (the app refetches over HTTP).
  Stream<Map<String, dynamic>> get alertsFired;
  Stream<Map<String, dynamic>> get flagsNew;

  Future<void> connect();
  void disconnect();

  /// Joins room `quote:SYMBOL`. Counted: two screens may join the same one.
  /// [lastPrice] only seeds the mock; the real server ignores it.
  void join(String symbol, {double? lastPrice});
  void leave(String symbol);

  void dispose();
}

String quoteRoom(String symbol) => 'quote:${symbol.toUpperCase()}';

/// Shared room bookkeeping for both implementations.
abstract class _BaseSocket implements SocketService {
  final _quotes = StreamController<QuoteUpdate>.broadcast();
  final _alerts = StreamController<Map<String, dynamic>>.broadcast();
  final _flags = StreamController<Map<String, dynamic>>.broadcast();
  final _status = ValueNotifier(SocketStatus.disconnected);
  final Map<String, int> _rooms = {};

  @override
  ValueListenable<SocketStatus> get status => _status;
  @override
  Stream<QuoteUpdate> get quotes => _quotes.stream;
  @override
  Stream<Map<String, dynamic>> get alertsFired => _alerts.stream;
  @override
  Stream<Map<String, dynamic>> get flagsNew => _flags.stream;

  @override
  void join(String symbol, {double? lastPrice}) {
    final s = symbol.toUpperCase();
    final n = (_rooms[s] ?? 0) + 1;
    _rooms[s] = n;
    if (n == 1) onJoin(s, lastPrice);
  }

  @override
  void leave(String symbol) {
    final s = symbol.toUpperCase();
    final n = (_rooms[s] ?? 0) - 1;
    if (n > 0) {
      _rooms[s] = n;
    } else if (_rooms.remove(s) != null) {
      onLeave(s);
    }
  }

  @protected
  void onJoin(String symbol, double? lastPrice);
  @protected
  void onLeave(String symbol);

  @override
  void dispose() {
    disconnect();
    _quotes.close();
    _alerts.close();
    _flags.close();
    _status.dispose();
  }
}

/// socket.io client. One connection, Firebase ID token in the handshake,
/// reconnects with backoff, rejoins rooms after a reconnect.
class SocketIoService extends _BaseSocket {
  SocketIoService({required this.url, required this.tokens});
  final String url;
  final TokenProvider tokens;
  io.Socket? _socket;

  @override
  Future<void> connect() async {
    if (_socket != null) return;
    _status.value = SocketStatus.connecting;
    final token = await tokens.idToken();
    if (token == null) {
      _status.value = SocketStatus.disconnected;
      return;
    }
    final socket = io.io(
      url,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableReconnection()
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(30000)
          .setRandomizationFactor(0.5)
          .disableAutoConnect()
          .build(),
    );
    _socket = socket;
    socket
      ..onConnect((_) {
        _status.value = SocketStatus.connected;
        for (final s in _rooms.keys) {
          socket.emit('join', quoteRoom(s));
        }
      })
      ..onDisconnect((_) => _status.value = SocketStatus.disconnected)
      ..onReconnectAttempt((_) async {
        // The ID token expires hourly: hand the server a fresh one each try.
        final t = await tokens.idToken();
        if (t != null) socket.auth = {'token': t};
        _status.value = SocketStatus.connecting;
      })
      ..on('quote:update', (data) {
        try {
          _quotes.add(QuoteUpdate.fromJson(Map<String, dynamic>.from(data as Map)));
        } catch (_) {/* a bad push is ignored; HTTP stays the truth */}
      })
      ..on('alert:fired', (d) {
        if (d is Map) _alerts.add(Map<String, dynamic>.from(d));
      })
      ..on('flag:new', (d) {
        if (d is Map) _flags.add(Map<String, dynamic>.from(d));
      })
      ..connect();
  }

  @override
  void disconnect() {
    _socket?.dispose();
    _socket = null;
    _status.value = SocketStatus.disconnected;
  }

  @override
  void onJoin(String symbol, double? lastPrice) {
    if (_status.value == SocketStatus.connected) _socket?.emit('join', quoteRoom(symbol));
  }

  @override
  void onLeave(String symbol) {
    if (_status.value == SocketStatus.connected) _socket?.emit('leave', quoteRoom(symbol));
  }
}

/// Fake ticks for dev and tests. With [tickEvery] null it never ticks, and
/// tests can push by hand with [emit] / [emitAlert] / [emitFlag].
class MockSocketService extends _BaseSocket {
  MockSocketService({this.tickEvery = const Duration(seconds: 3), Random? random})
      : _random = random ?? Random();
  final Duration? tickEvery;
  final Random _random;
  final Map<String, double> _last = {};
  Timer? _timer;
  bool _on = false;

  @override
  Future<void> connect() async {
    if (_on) return;
    _on = true;
    _status.value = SocketStatus.connected;
    final every = tickEvery;
    if (every != null) _timer = Timer.periodic(every, (_) => _tick());
  }

  @override
  void disconnect() {
    _on = false;
    _timer?.cancel();
    _timer = null;
    _status.value = SocketStatus.disconnected;
  }

  @override
  void onJoin(String symbol, double? lastPrice) {
    if (lastPrice != null) _last[symbol] = lastPrice;
  }

  @override
  void onLeave(String symbol) {}

  void _tick() {
    for (final s in _rooms.keys) {
      final prev = _last[s] ?? (500 + (s.hashCode.abs() % 2500)).toDouble();
      // A small random walk, at most about 0.4% a tick.
      final next = double.parse((prev * (1 + (_random.nextDouble() - 0.5) * 0.008)).toStringAsFixed(2));
      _last[s] = next;
      emit(s, next, prev);
    }
  }

  /// Pushes one price tick as the server would send it.
  void emit(String symbol, double price, double previous) {
    final now = DateTime.now().toUtc();
    final change = double.parse((price - previous).toStringAsFixed(2));
    final pct = previous == 0 ? 0.0 : double.parse((change / previous * 100).toStringAsFixed(2));
    Metric m(double v, MetricUnit u, String d) =>
        Metric(value: v, unit: u, display: d, source: 'NSE (delayed)', asOf: now);
    _quotes.add(QuoteUpdate(
      symbol.toUpperCase(),
      Quote(
        price: m(price, MetricUnit.inr, formatInr(price)),
        change: m(change, MetricUnit.inr, '${change >= 0 ? '+' : '-'}${formatInr(change.abs())}'),
        changePct: m(pct, MetricUnit.pct, '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(2)}%'),
      ),
    ));
  }

  void emitAlert(Map<String, dynamic> payload) => _alerts.add(payload);
  void emitFlag(Map<String, dynamic> payload) => _flags.add(payload);
}
