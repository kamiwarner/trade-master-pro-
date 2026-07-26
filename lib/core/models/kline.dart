import 'package:equatable/equatable.dart';

/// Represents a single candlestick / kline from Binance.
class Kline extends Equatable {
  const Kline({
    required this.openTime,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
    required this.closeTime,
  });

  final DateTime openTime;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;
  final DateTime closeTime;

  bool get isBullish => close >= open;

  double get bodySize => (close - open).abs();
  double get range => high - low;

  /// Parse from Binance kline array format.
  factory Kline.fromList(List<dynamic> list) {
    return Kline(
      openTime: DateTime.fromMillisecondsSinceEpoch(list[0] as int),
      open: double.parse(list[1].toString()),
      high: double.parse(list[2].toString()),
      low: double.parse(list[3].toString()),
      close: double.parse(list[4].toString()),
      volume: double.parse(list[5].toString()),
      closeTime: DateTime.fromMillisecondsSinceEpoch(list[6] as int),
    );
  }

  @override
  List<Object?> get props => [openTime, open, high, low, close, volume];
}
