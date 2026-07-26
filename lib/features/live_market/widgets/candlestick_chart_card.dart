import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/binance_provider.dart';

/// Candlestick / OHLC chart using fl_chart.
/// TODO: Replace placeholder with a proper candlestick renderer once fl_chart
///       candlestick support stabilises or swap in `candlesticks` package.
class CandlestickChartCard extends ConsumerWidget {
  const CandlestickChartCard({
    super.key,
    required this.symbol,
    required this.interval,
  });

  final String symbol;
  final String interval;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final klinesAsync = ref.watch(klinesProvider((symbol: symbol, interval: interval)));

    return klinesAsync.when(
      data: (klines) {
        if (klines.isEmpty) {
          return const Center(
            child: Text('No data', style: TextStyle(color: AppColors.textMuted)),
          );
        }

        final closes = klines.map((k) => k.close).toList();
        final minVal = closes.reduce((a, b) => a < b ? a : b);
        final maxVal = closes.reduce((a, b) => a > b ? a : b);
        final range = maxVal - minVal;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Price range labels
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'H: \$${maxVal.toStringAsFixed(2)}',
                    style: const TextStyle(color: AppColors.bullish, fontSize: 12),
                  ),
                  Text(
                    'L: \$${minVal.toStringAsFixed(2)}',
                    style: const TextStyle(color: AppColors.bearish, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Candle bars
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: klines.take(60).map((k) {
                    final isBull = k.isBullish;
                    final color = isBull ? AppColors.bullish : AppColors.bearish;
                    final bodyPct = range > 0 ? k.bodySize / range : 0.01;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Container(
                                width: 2,
                                color: color.withOpacity(0.5),
                              ),
                            ),
                            Container(
                              height: (bodyPct * 200).clamp(2.0, 200.0),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                width: 2,
                                color: color.withOpacity(0.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 8),
              Text(
                '${klines.length} candles · $interval',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
      ),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, color: AppColors.textMuted, size: 40),
            const SizedBox(height: 8),
            Text('Failed to load chart', style: const TextStyle(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
