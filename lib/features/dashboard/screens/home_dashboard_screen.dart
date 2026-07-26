import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../widgets/market_summary_card.dart';
import '../widgets/portfolio_chart_card.dart';
import '../widgets/quick_stats_row.dart';
import '../widgets/top_movers_list.dart';
import '../widgets/ai_signal_banner.dart';

class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── App bar
            SliverAppBar(
              floating: true,
              backgroundColor: AppColors.background,
              title: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.secondary],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.candlestick_chart_rounded, size: 20, color: Colors.black),
                  ),
                  const SizedBox(width: 10),
                  const Text('Trade Master', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined, color: AppColors.textSecondary),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
                  onPressed: () {},
                ),
                const SizedBox(width: 4),
              ],
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 8),

                  // ── AI Signal banner
                  const AiSignalBanner()
                      .animate()
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.1, end: 0),

                  const SizedBox(height: 16),

                  // ── Portfolio summary
                  const PortfolioChartCard()
                      .animate()
                      .fadeIn(delay: 100.ms),

                  const SizedBox(height: 16),

                  // ── Quick stats row
                  const QuickStatsRow()
                      .animate()
                      .fadeIn(delay: 150.ms),

                  const SizedBox(height: 20),

                  // ── Market summary
                  _SectionHeader(
                    title: 'Live Market',
                    actionLabel: 'See all',
                    onAction: () {},
                  ),
                  const SizedBox(height: 12),
                  const MarketSummaryCard(symbol: 'BTCUSDT')
                      .animate()
                      .fadeIn(delay: 200.ms),
                  const SizedBox(height: 10),
                  const MarketSummaryCard(symbol: 'ETHUSDT')
                      .animate()
                      .fadeIn(delay: 230.ms),
                  const SizedBox(height: 10),
                  const MarketSummaryCard(symbol: 'BNBUSDT')
                      .animate()
                      .fadeIn(delay: 260.ms),

                  const SizedBox(height: 20),

                  // ── Top movers
                  _SectionHeader(
                    title: 'Top Movers',
                    actionLabel: 'More',
                    onAction: () {},
                  ),
                  const SizedBox(height: 12),
                  const TopMoversList()
                      .animate()
                      .fadeIn(delay: 300.ms),

                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.actionLabel, required this.onAction});

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          child: Text(
            actionLabel,
            style: const TextStyle(color: AppColors.primary, fontSize: 13),
          ),
        ),
      ],
    );
  }
}
