import 'package:equatable/equatable.dart';

enum TradeSignal { buy, sell, hold }

enum EmaTrend { bullish, bearish, neutral }

/// Full EMA analysis result for a single symbol.
class EmaAnalysis extends Equatable {
  const EmaAnalysis({
    required this.symbol,
    required this.interval,
    required this.ema9,
    required this.ema21,
    required this.ema50,
    required this.ema200,
    required this.trend9,
    required this.trend21,
    required this.trend50,
    required this.trend200,
    required this.overallSignal,
    required this.confidence,
    required this.reason,
    required this.timestamp,
  });

  final String symbol;
  final String interval;
  final double ema9;
  final double ema21;
  final double ema50;
  final double ema200;
  final EmaTrend trend9;
  final EmaTrend trend21;
  final EmaTrend trend50;
  final EmaTrend trend200;
  final TradeSignal overallSignal;
  final double confidence;   // 0.0 – 1.0
  final String reason;
  final DateTime timestamp;

  bool get isGoldenCross => ema50 > ema200;
  bool get isDeathCross => ema50 < ema200;

  @override
  List<Object?> get props =>
      [symbol, interval, ema9, ema21, ema50, ema200, overallSignal, timestamp];
}
