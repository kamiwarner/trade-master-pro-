import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../ema_engine/models/ema_result.dart';

class IndicatorRow extends StatelessWidget {
  const IndicatorRow({
    super.key,
    required this.label,
    required this.value,
    required this.trend,
  });

  final String label;
  final String value;
  final EmaTrend trend;

  @override
  Widget build(BuildContext context) {
    final color = trend == EmaTrend.bullish
        ? AppColors.bullish
        : trend == EmaTrend.bearish
            ? AppColors.bearish
            : AppColors.neutral;

    final trendLabel = trend == EmaTrend.bullish
        ? 'Bullish'
        : trend == EmaTrend.bearish
            ? 'Bearish'
            : 'Neutral';

    final trendIcon = trend == EmaTrend.bullish
        ? Icons.arrow_upward_rounded
        : trend == EmaTrend.bearish
            ? Icons.arrow_downward_rounded
            : Icons.remove_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Row(
            children: [
              Icon(trendIcon, color: color, size: 14),
              const SizedBox(width: 4),
              Text(trendLabel,
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
