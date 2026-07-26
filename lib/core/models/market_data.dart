import 'package:equatable/equatable.dart';

class MarketData extends Equatable {
  const MarketData({
    required this.symbol,
    required this.price,
    this.priceChangePercent,
    this.highPrice,
    this.lowPrice,
    this.volume,
    this.quoteVolume,
  });

  final String symbol;
  final double price;
  final double? priceChangePercent;
  final double? highPrice;
  final double? lowPrice;
  final double? volume;
  final double? quoteVolume;

  bool get isBullish => (priceChangePercent ?? 0) >= 0;

  factory MarketData.fromJson(Map<String, dynamic> json) {
    return MarketData(
      symbol: json['symbol'] as String? ?? '',
      price: double.tryParse(json['price']?.toString() ?? json['lastPrice']?.toString() ?? '0') ?? 0,
      priceChangePercent: double.tryParse(json['priceChangePercent']?.toString() ?? ''),
      highPrice: double.tryParse(json['highPrice']?.toString() ?? ''),
      lowPrice: double.tryParse(json['lowPrice']?.toString() ?? ''),
      volume: double.tryParse(json['volume']?.toString() ?? ''),
      quoteVolume: double.tryParse(json['quoteVolume']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'price': price.toString(),
        'priceChangePercent': priceChangePercent?.toString(),
        'highPrice': highPrice?.toString(),
        'lowPrice': lowPrice?.toString(),
        'volume': volume?.toString(),
        'quoteVolume': quoteVolume?.toString(),
      };

  @override
  List<Object?> get props => [symbol, price, priceChangePercent];
}
