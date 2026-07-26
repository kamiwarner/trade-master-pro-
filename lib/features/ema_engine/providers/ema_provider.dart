import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/providers/binance_provider.dart';
import '../models/ema_result.dart';
import '../services/ema_calculator.dart';

part 'ema_provider.g.dart';

/// Watches live kline data from Binance and runs EMA analysis.
/// Re-evaluates whenever the klines data refreshes.
@riverpod
Future<EmaAnalysis> emaAnalysis(
  EmaAnalysisRef ref,
  String symbol, {
  String interval = '1h',
}) async {
  final klinesAsync = ref.watch(
    klinesProvider((symbol: symbol, interval: interval)),
  );

  return klinesAsync.when(
    data: (klines) {
      final closes = klines.map((k) => k.close).toList();
      return EmaCalculator.analyze(
        symbol: symbol,
        interval: interval,
        closes: closes,
      );
    },
    loading: () => EmaAnalysis(
      symbol: symbol,
      interval: interval,
      ema9: 0,
      ema21: 0,
      ema50: 0,
      ema200: 0,
      trend9: EmaTrend.neutral,
      trend21: EmaTrend.neutral,
      trend50: EmaTrend.neutral,
      trend200: EmaTrend.neutral,
      overallSignal: TradeSignal.hold,
      confidence: 0,
      reason: 'Loading...',
      timestamp: DateTime.now(),
    ),
    error: (e, _) => throw e,
  );
}
