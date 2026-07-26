import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/providers/binance_provider.dart';
import '../widgets/candlestick_chart_card.dart';
import '../widgets/order_book_widget.dart';
import '../widgets/trade_feed_widget.dart';

class LiveMarketScreen extends ConsumerStatefulWidget {
  const LiveMarketScreen({super.key});

  @override
  ConsumerState<LiveMarketScreen> createState() => _LiveMarketScreenState();
}

class _LiveMarketScreenState extends ConsumerState<LiveMarketScreen>
    with SingleTickerProviderStateMixin {
  String _selectedSymbol = 'BTCUSDT';
  String _selectedInterval = '1h';
  late TabController _tabController;

  static const _symbols = ['BTCUSDT', 'ETHUSDT', 'BNBUSDT', 'SOLUSDT', 'XRPUSDT'];
  static const _intervals = ['1m', '5m', '15m', '1h', '4h', '1d'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tickerAsync = ref.watch(tickerProvider(_selectedSymbol));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Live Market'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: _symbols.map((s) {
                final selected = s == _selectedSymbol;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSymbol = s),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      s.replaceAll('USDT', ''),
                      style: TextStyle(
                        color: selected ? Colors.black : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // ── Ticker price header
          tickerAsync.when(
            data: (data) => _TickerHeader(
              symbol: _selectedSymbol,
              price: data.price.toStringAsFixed(2),
              change: data.priceChangePercent?.toStringAsFixed(2) ?? '0',
            ),
            loading: () => const _TickerHeaderSkeleton(),
            error: (_, __) => const SizedBox(height: 70),
          ),

          // ── Interval selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _intervals.map((i) {
                final selected = i == _selectedInterval;
                return GestureDetector(
                  onTap: () => setState(() => _selectedInterval = i),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.secondary.withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? AppColors.secondary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      i,
                      style: TextStyle(
                        color: selected ? AppColors.secondary : AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // ── Tab bar
          TabBar(
            controller: _tabController,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            tabs: const [
              Tab(text: 'Chart'),
              Tab(text: 'Order Book'),
              Tab(text: 'Trades'),
            ],
          ),

          // ── Tab views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                CandlestickChartCard(
                  symbol: _selectedSymbol,
                  interval: _selectedInterval,
                ).animate().fadeIn(),
                OrderBookWidget(symbol: _selectedSymbol).animate().fadeIn(),
                TradeFeedWidget(symbol: _selectedSymbol).animate().fadeIn(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TickerHeader extends StatelessWidget {
  const _TickerHeader({required this.symbol, required this.price, required this.change});
  final String symbol;
  final String price;
  final String change;

  @override
  Widget build(BuildContext context) {
    final isBull = double.tryParse(change) != null && double.parse(change) >= 0;
    final color = isBull ? AppColors.bullish : AppColors.bearish;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('\$$price',
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5)),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              '${isBull ? '+' : ''}$change%',
              style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: const [
                Icon(Icons.circle, color: AppColors.bullish, size: 8),
                SizedBox(width: 6),
                Text('LIVE', style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TickerHeaderSkeleton extends StatelessWidget {
  const _TickerHeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
