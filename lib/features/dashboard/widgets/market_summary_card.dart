import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class MarketSummaryCard extends StatelessWidget {
  const MarketSummaryCard({super.key, required this.symbol});

  final String symbol;

  // TODO: wire to BinanceService provider
  static const _mockData = {
    'BTCUSDT': {'price': '\$67,420.00', 'change': '+2.34%', 'bull': true},
    'ETHUSDT': {'price': '\$3,512.80', 'change': '+1.18%', 'bull': true},
    'BNBUSDT': {'price': '\$582.40',   'change': '-0.72%', 'bull': false},
  };

  @override
  Widget build(BuildContext context) {
    final data = _mockData[symbol] ?? {'price': '--', 'change': '--', 'bull': true};
    final isBull = data['bull'] as bool;
    final changeColor = isBull ? AppColors.bullish : AppColors.bearish;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                symbol.replaceAll('USDT', ''),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Name + pair
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  symbol.replaceAll('USDT', ''),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '/ USDT',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),

          // Price + change
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data['price'] as String,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: changeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  data['change'] as String,
                  style: TextStyle(color: changeColor, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
