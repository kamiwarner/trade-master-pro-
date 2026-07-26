import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class QuickStatsRow extends StatelessWidget {
  const QuickStatsRow({super.key});

  static const _stats = [
    {'label': 'Open P&L', 'value': '+\$842', 'color': 0xFF22C55E},
    {'label': 'Win Rate',  'value': '68.4%',  'color': 0xFF3B82F6},
    {'label': 'Trades',    'value': '142',    'color': 0xFFF59E0B},
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _stats.map((s) {
        final color = Color(s['color'] as int);
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(
              right: _stats.last == s ? 0 : 10,
            ),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(height: 8),
                Text(
                  s['value'] as String,
                  style: TextStyle(
                    color: color,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  s['label'] as String,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
