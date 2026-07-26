import '../models/ema_result.dart';

/// Pure Dart EMA calculation engine.
///
/// Usage:
///   final closes = klines.map((k) => k.close).toList();
///   final analysis = EmaCalculator.analyze(symbol: 'BTCUSDT', interval: '1h', closes: closes);
class EmaCalculator {
  EmaCalculator._();

  // ──────────────────────────────────────────
  // Core EMA calculation
  // ──────────────────────────────────────────

  /// Calculate Exponential Moving Average for a list of [prices].
  /// Returns null if there are fewer prices than [period].
  static double? calculate(List<double> prices, int period) {
    if (prices.length < period) return null;

    // Seed with simple MA of first [period] candles
    double sma = 0;
    for (int i = 0; i < period; i++) {
      sma += prices[i];
    }
    sma /= period;

    final multiplier = 2.0 / (period + 1);
    double ema = sma;

    for (int i = period; i < prices.length; i++) {
      ema = (prices[i] - ema) * multiplier + ema;
    }

    return ema;
  }

  /// Calculate a full EMA series (all intermediate values).
  static List<double> series(List<double> prices, int period) {
    if (prices.length < period) return [];

    double sma = 0;
    for (int i = 0; i < period; i++) {
      sma += prices[i];
    }
    sma /= period;

    final multiplier = 2.0 / (period + 1);
    final result = <double>[sma];
    double ema = sma;

    for (int i = period; i < prices.length; i++) {
      ema = (prices[i] - ema) * multiplier + ema;
      result.add(ema);
    }

    return result;
  }

  // ──────────────────────────────────────────
  // Full analysis
  // ──────────────────────────────────────────

  /// Run a full EMA analysis on [closes] and return an [EmaAnalysis].
  static EmaAnalysis analyze({
    required String symbol,
    required String interval,
    required List<double> closes,
  }) {
    final currentPrice = closes.isNotEmpty ? closes.last : 0;

    final ema9   = calculate(closes, 9)   ?? currentPrice;
    final ema21  = calculate(closes, 21)  ?? currentPrice;
    final ema50  = calculate(closes, 50)  ?? currentPrice;
    final ema200 = calculate(closes, 200) ?? currentPrice;

    final trend9   = _trend(currentPrice, ema9);
    final trend21  = _trend(currentPrice, ema21);
    final trend50  = _trend(currentPrice, ema50);
    final trend200 = _trend(currentPrice, ema200);

    final signal = _overallSignal(
      currentPrice: currentPrice,
      ema9: ema9,
      ema21: ema21,
      ema50: ema50,
      ema200: ema200,
    );

    return EmaAnalysis(
      symbol: symbol,
      interval: interval,
      ema9: ema9,
      ema21: ema21,
      ema50: ema50,
      ema200: ema200,
      trend9: trend9,
      trend21: trend21,
      trend50: trend50,
      trend200: trend200,
      overallSignal: signal.signal,
      confidence: signal.confidence,
      reason: signal.reason,
      timestamp: DateTime.now(),
    );
  }

  // ──────────────────────────────────────────
  // Helpers
  // ──────────────────────────────────────────

  static EmaTrend _trend(double price, double ema) {
    const tolerance = 0.002; // 0.2% band
    final diff = (price - ema) / ema;
    if (diff > tolerance) return EmaTrend.bullish;
    if (diff < -tolerance) return EmaTrend.bearish;
    return EmaTrend.neutral;
  }

  static ({TradeSignal signal, double confidence, String reason}) _overallSignal({
    required double currentPrice,
    required double ema9,
    required double ema21,
    required double ema50,
    required double ema200,
  }) {
    int bullPoints = 0;
    int bearPoints = 0;
    final reasons = <String>[];

    // Price vs EMAs
    if (currentPrice > ema9) {
      bullPoints++;
      reasons.add('Price above EMA 9');
    } else {
      bearPoints++;
    }
    if (currentPrice > ema21) {
      bullPoints++;
      reasons.add('Price above EMA 21');
    } else {
      bearPoints++;
    }
    if (currentPrice > ema50) {
      bullPoints++;
      reasons.add('Price above EMA 50');
    } else {
      bearPoints++;
    }
    if (currentPrice > ema200) {
      bullPoints++;
      reasons.add('Price above EMA 200 (macro bull)');
    } else {
      bearPoints++;
    }

    // EMA alignment (short > long = bullish stack)
    if (ema9 > ema21) { bullPoints++; reasons.add('EMA 9/21 bullish cross'); }
    else bearPoints++;

    if (ema21 > ema50) { bullPoints++; reasons.add('EMA 21/50 alignment'); }
    else bearPoints++;

    if (ema50 > ema200) { bullPoints++; reasons.add('Golden cross (50 > 200)'); }
    else { bearPoints++; reasons.add('Death cross (50 < 200)'); }

    final total = bullPoints + bearPoints;
    final confidence = bullPoints > bearPoints
        ? bullPoints / total
        : bearPoints / total;

    if (bullPoints > bearPoints + 1) {
      return (
        signal: TradeSignal.buy,
        confidence: confidence,
        reason: reasons.take(2).join(' · '),
      );
    } else if (bearPoints > bullPoints + 1) {
      return (
        signal: TradeSignal.sell,
        confidence: confidence,
        reason: 'Bearish EMA alignment · price below key levels',
      );
    } else {
      return (
        signal: TradeSignal.hold,
        confidence: 0.5,
        reason: 'Mixed signals — wait for confirmation',
      );
    }
  }
}
