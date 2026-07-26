import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TopMoversList extends StatelessWidget {
  const TopMoversList({super.key});

  static const _movers = [
    {'symbol': 'SOLUSDT',  'name': 'Solana',    'change': '+8.42%',  'price': '\$182.30', 'bull': true},
    {'symbol': 'AVAXUSDT', 'name': 'Avalanche', 'change': '+6.11%',  'price': '\$38.70',  'bull': true},
    {'symbol': 'DOTUSDT',  'name': 'Polkadot',  'change': '-4.23%',  'price': '\$7.84',   'bull': false},
    {'symbol': 'MATICUSDT','name': 'Polygon',   'change': '-3.17%',  'price': '\$0.88',   'bull': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _movers.map((m) {
        final isBull = m['bull'] as bool;
        final color = isBull ? AppColors.bullish : AppColors.bearish;
        final icon = isBull ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m['symbol']!.replaceAll('USDT', ''),
                      style: const TextStyle(
                        color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      m['name'] as String,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(
                m['price'] as String,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  m['change'] as String,
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
