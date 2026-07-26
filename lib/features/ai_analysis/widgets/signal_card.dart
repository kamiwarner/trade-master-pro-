import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../ema_engine/models/ema_result.dart';

class SignalCard extends StatelessWidget {
  const SignalCard({super.key, required this.analysis});

  final EmaAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    final isLong = analysis.overallSignal == TradeSignal.buy;
    final isShort = analysis.overallSignal == TradeSignal.sell;
    final signalColor = isLong ? AppColors.bullish : isShort ? AppColors.bearish : AppColors.neutral;
    final signalLabel = isLong ? 'LONG' : isShort ? 'SHORT' : 'HOLD';
    final signalIcon = isLong
        ? Icons.trending_up_rounded
        : isShort
            ? Icons.trending_down_rounded
            : Icons.trending_flat_rounded;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [signalColor.withOpacity(0.12), AppColors.card],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: signalColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: signalColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(signalIcon, color: signalColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Recommendation',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      signalLabel,
                      style: TextStyle(
                        color: signalColor,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: signalColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${(analysis.confidence * 100).toStringAsFixed(0)}% confidence',
                        style: TextStyle(color: signalColor, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  analysis.reason,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
