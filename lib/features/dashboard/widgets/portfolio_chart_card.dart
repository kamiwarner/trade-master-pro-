import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';

class PortfolioChartCard extends StatelessWidget {
  const PortfolioChartCard({super.key});

  // Mock portfolio data — replace with real account data from BinanceService
  static const _totalValue = '\$24,831.56';
  static const _dailyPnl = '+\$1,234.20';
  static const _dailyPct = '+5.23%';

  List<FlSpot> get _spots => const [
        FlSpot(0, 18200),
        FlSpot(1, 19100),
        FlSpot(2, 18750),
        FlSpot(3, 20300),
        FlSpot(4, 21100),
        FlSpot(5, 20800),
        FlSpot(6, 22400),
        FlSpot(7, 23100),
        FlSpot(8, 22600),
        FlSpot(9, 24831),
      ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.card, AppColors.surfaceElevated],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Text(
                'Portfolio Value',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const Spacer(),
              _ChipButton(label: '1D', selected: true, onTap: () {}),
              const SizedBox(width: 6),
              _ChipButton(label: '1W', selected: false, onTap: () {}),
              const SizedBox(width: 6),
              _ChipButton(label: '1M', selected: false, onTap: () {}),
            ],
          ),
          const SizedBox(height: 8),

          // Value
          const Text(
            _totalValue,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.arrow_upward_rounded, color: AppColors.bullish, size: 14),
              const SizedBox(width: 4),
              const Text(
                '$_dailyPnl  $_dailyPct',
                style: TextStyle(color: AppColors.bullish, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 6),
              const Text('today', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 20),

          // Chart
          SizedBox(
            height: 120,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _spots,
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.25),
                          AppColors.primary.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.surface,
                    getTooltipItems: (spots) => spots.map((s) {
                      return LineTooltipItem(
                        '\$${s.y.toStringAsFixed(0)}',
                        const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipButton extends StatelessWidget {
  const _ChipButton({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.primary.withOpacity(0.5) : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primary : AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
