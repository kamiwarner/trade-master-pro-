import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/market_data.dart';
import '../models/kline.dart';

/// Binance API service — REST + WebSocket.
///
/// To activate:
///   1. Store your keys via [saveApiCredentials].
///   2. Call [initialize] once at app startup.
///
/// REST base:   https://api.binance.com
/// WS  base:   wss://stream.binance.com:9443/ws
class BinanceService {
  static const _restBase = 'https://api.binance.com';
  static const _wsBase = 'wss://stream.binance.com:9443/ws';
  static const _apiKeyHeader = 'X-MBX-APIKEY';

  static const _storageKeyApiKey = 'binance_api_key';
  static const _storageKeySecret = 'binance_secret';

  final _storage = const FlutterSecureStorage();
  final _logger = Logger();

  late final Dio _dio;
  String? _apiKey;

  // Active WebSocket subscriptions
  final Map<String, WebSocketChannel> _wsChannels = {};
  final Map<String, StreamController<dynamic>> _streamControllers = {};

  /// Call once during app init.
  Future<void> initialize() async {
    _apiKey = await _storage.read(key: _storageKeyApiKey);

    _dio = Dio(
      BaseOptions(
        baseUrl: _restBase,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          if (_apiKey != null) _apiKeyHeader: _apiKey,
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (e, handler) {
          _logger.e('Binance REST error', error: e.message);
          handler.next(e);
        },
      ),
    );

    _logger.i('BinanceService initialized. API key present: ${_apiKey != null}');
  }

  // ──────────────────────────────────────────
  // Credential management
  // ──────────────────────────────────────────

  Future<void> saveApiCredentials(String apiKey, String secret) async {
    await _storage.write(key: _storageKeyApiKey, value: apiKey);
    await _storage.write(key: _storageKeySecret, value: secret);
    _apiKey = apiKey;
    _dio.options.headers[_apiKeyHeader] = apiKey;
  }

  Future<void> clearApiCredentials() async {
    await _storage.delete(key: _storageKeyApiKey);
    await _storage.delete(key: _storageKeySecret);
    _apiKey = null;
    _dio.options.headers.remove(_apiKeyHeader);
  }

  Future<bool> hasCredentials() async {
    final key = await _storage.read(key: _storageKeyApiKey);
    return key != null && key.isNotEmpty;
  }

  // ──────────────────────────────────────────
  // Public REST endpoints (no auth required)
  // ──────────────────────────────────────────

  /// Fetch current price for a symbol (e.g. "BTCUSDT").
  Future<MarketData> getTickerPrice(String symbol) async {
    final res = await _dio.get(
      '/api/v3/ticker/price',
      queryParameters: {'symbol': symbol.toUpperCase()},
    );
    return MarketData.fromJson(res.data as Map<String, dynamic>);
  }

  /// Fetch 24-hr stats for a symbol.
  Future<Map<String, dynamic>> get24hrStats(String symbol) async {
    final res = await _dio.get(
      '/api/v3/ticker/24hr',
      queryParameters: {'symbol': symbol.toUpperCase()},
    );
    return res.data as Map<String, dynamic>;
  }

  /// Fetch top N symbols by volume.
  Future<List<MarketData>> getTopSymbols({int limit = 20}) async {
    final res = await _dio.get('/api/v3/ticker/24hr');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    list.sort((a, b) {
      final volA = double.tryParse(a['quoteVolume'] as String? ?? '0') ?? 0;
      final volB = double.tryParse(b['quoteVolume'] as String? ?? '0') ?? 0;
      return volB.compareTo(volA);
    });
    return list
        .take(limit)
        .map((e) => MarketData.fromJson(e))
        .toList();
  }

  /// Fetch kline / candlestick data.
  /// [interval] e.g. "1m", "5m", "1h", "1d"
  Future<List<Kline>> getKlines({
    required String symbol,
    required String interval,
    int limit = 200,
  }) async {
    final res = await _dio.get(
      '/api/v3/klines',
      queryParameters: {
        'symbol': symbol.toUpperCase(),
        'interval': interval,
        'limit': limit,
      },
    );
    return (res.data as List).map((e) => Kline.fromList(e as List)).toList();
  }

  // ──────────────────────────────────────────
  // Authenticated REST endpoints
  // ──────────────────────────────────────────

  /// Fetch account information (requires API key + signature).
  /// Signature logic should be implemented before calling this endpoint.
  Future<Map<String, dynamic>> getAccountInfo() async {
    if (_apiKey == null) throw Exception('API key not set');
    // TODO: add HMAC-SHA256 signature with timestamp
    final res = await _dio.get('/api/v3/account');
    return res.data as Map<String, dynamic>;
  }

  // ──────────────────────────────────────────
  // WebSocket streams
  // ──────────────────────────────────────────

  /// Subscribe to real-time trade stream for a symbol.
  /// Returns a broadcast stream of raw JSON maps.
  Stream<Map<String, dynamic>> subscribeTradeStream(String symbol) {
    final streamKey = '${symbol.toLowerCase()}@trade';
    return _openWsStream(streamKey);
  }

  /// Subscribe to kline stream.
  Stream<Map<String, dynamic>> subscribeKlineStream(String symbol, String interval) {
    final streamKey = '${symbol.toLowerCase()}@kline_$interval';
    return _openWsStream(streamKey);
  }

  /// Subscribe to mini ticker stream.
  Stream<Map<String, dynamic>> subscribeMiniTicker(String symbol) {
    final streamKey = '${symbol.toLowerCase()}@miniTicker';
    return _openWsStream(streamKey);
  }

  Stream<Map<String, dynamic>> _openWsStream(String streamKey) {
    if (_streamControllers.containsKey(streamKey)) {
      return _streamControllers[streamKey]!.stream as Stream<Map<String, dynamic>>;
    }

    final controller = StreamController<Map<String, dynamic>>.broadcast();
    final channel = WebSocketChannel.connect(Uri.parse('$_wsBase/$streamKey'));

    channel.stream.listen(
      (data) {
        try {
          controller.add(jsonDecode(data as String) as Map<String, dynamic>);
        } catch (e) {
          _logger.w('WS parse error for $streamKey: $e');
        }
      },
      onError: (e) {
        _logger.e('WS error for $streamKey: $e');
        controller.addError(e);
      },
      onDone: () {
        _logger.i('WS closed: $streamKey');
        _streamControllers.remove(streamKey);
        _wsChannels.remove(streamKey);
        controller.close();
      },
    );

    _wsChannels[streamKey] = channel;
    _streamControllers[streamKey] = controller;
    return controller.stream;
  }

  void unsubscribeStream(String streamKey) {
    _wsChannels[streamKey]?.sink.close();
    _wsChannels.remove(streamKey);
    _streamControllers[streamKey]?.close();
    _streamControllers.remove(streamKey);
  }

  void disposeAll() {
    for (final key in _wsChannels.keys.toList()) {
      unsubscribeStream(key);
    }
  }
}
