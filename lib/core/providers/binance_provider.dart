import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/kline.dart';
import '../models/market_data.dart';
import '../services/binance_service.dart';

part 'binance_provider.g.dart';

// ──────────────────────────────────────────
// Service singleton
// ──────────────────────────────────────────

final binanceServiceProvider = Provider<BinanceService>((ref) {
  final service = BinanceService();
  ref.onDispose(service.disposeAll);
  return service;
});

final binanceInitProvider = FutureProvider<void>((ref) async {
  await ref.read(binanceServiceProvider).initialize();
});

// ──────────────────────────────────────────
// Ticker (current price + 24hr stats)
// ──────────────────────────────────────────

@riverpod
Future<MarketData> ticker(TickerRef ref, String symbol) async {
  await ref.watch(binanceInitProvider.future);
  final service = ref.read(binanceServiceProvider);
  final data = await service.get24hrStats(symbol);
  return MarketData.fromJson(data);
}

// ──────────────────────────────────────────
// Klines (candlestick data)
// ──────────────────────────────────────────

typedef KlineParams = ({String symbol, String interval});

@riverpod
Future<List<Kline>> klines(KlinesRef ref, KlineParams params) async {
  await ref.watch(binanceInitProvider.future);
  final service = ref.read(binanceServiceProvider);
  return service.getKlines(
    symbol: params.symbol,
    interval: params.interval,
    limit: 200,
  );
}

// ──────────────────────────────────────────
// Top movers
// ──────────────────────────────────────────

@riverpod
Future<List<MarketData>> topMovers(TopMoversRef ref, {int limit = 20}) async {
  await ref.watch(binanceInitProvider.future);
  final service = ref.read(binanceServiceProvider);
  return service.getTopSymbols(limit: limit);
}

// ──────────────────────────────────────────
// Live trade stream (WebSocket)
// ──────────────────────────────────────────

@riverpod
Stream<Map<String, dynamic>> tradeStream(TradeStreamRef ref, String symbol) {
  final service = ref.read(binanceServiceProvider);
  final stream = service.subscribeTradeStream(symbol);

  ref.onDispose(() {
    service.unsubscribeStream('${symbol.toLowerCase()}@trade');
  });

  return stream;
}

// ──────────────────────────────────────────
// Live mini ticker stream (WebSocket)
// ──────────────────────────────────────────

@riverpod
Stream<Map<String, dynamic>> miniTickerStream(
  MiniTickerStreamRef ref,
  String symbol,
) {
  final service = ref.read(binanceServiceProvider);
  final stream = service.subscribeMiniTicker(symbol);

  ref.onDispose(() {
    service.unsubscribeStream('${symbol.toLowerCase()}@miniTicker');
  });

  return stream;
}
