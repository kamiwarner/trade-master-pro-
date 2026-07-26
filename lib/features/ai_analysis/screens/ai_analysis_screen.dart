import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../ema_engine/providers/ema_provider.dart';
import '../widgets/signal_card.dart';
import '../widgets/indicator_row.dart';
import '../widgets/ai_insight_card.dart';

class AiAnalysisScreen extends ConsumerStatefulWidget {
  const AiAnalysisScreen({super.key});

  @override
  ConsumerState<AiAnalysisScreen> createState() => _AiAnalysisScreenState();
}

class _AiAnalysisScreenState extends ConsumerState<AiAnalysisScreen> {
  String _selectedSymbol = 'BTCUSDT';
  String _selectedInterval = '1h';

  static const _symbols = ['BTCUSDT', 'ETHUSDT', 'BNBUSDT', 'SOLUSDT', 'AVAXUSDT'];
  static const _intervals = ['15m', '1h', '4h', '1d'];

  @override
  Widget build(BuildContext context) {
    final emaState = ref.watch(emaAnalysisProvider(_selectedSymbol));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI Analysis'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: AppColors.textSecondary),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        children: [
          // ── Symbol + Interval selectors
          Row(
            children: [
              Expanded(child: _DropdownSelector(
                value: _selectedSymbol,
                items: _symbols,
                onChanged: (v) => setState(() => _selectedSymbol = v!),
                label: 'Symbol',
              )),
              const SizedBox(width: 10),
              Expanded(child: _DropdownSelector(
                value: _selectedInterval,
                items: _intervals,
                onChanged: (v) => setState(() => _selectedInterval = v!),
                label: 'Interval',
              )),
            ],
          ),
          const SizedBox(height: 20),

          // ── Overall AI signal
          emaState.when(
            data: (analysis) => SignalCard(analysis: analysis)
                .animate()
                .fadeIn(duration: 400.ms),
            loading: () => const _LoadingCard(height: 120),
            error: (e, _) => _ErrorCard(message: e.toString()),
          ),
          const SizedBox(height: 16),

          // ── AI Insight
          const AiInsightCard()
              .animate()
              .fadeIn(delay: 100.ms),
          const SizedBox(height: 16),

          // ── EMA Indicator breakdown
          Text('EMA Indicators', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          emaState.when(
            data: (analysis) => Column(
              children: [
                IndicatorRow(label: 'EMA 9',  value: analysis.ema9.toStringAsFixed(2),  trend: analysis.trend9),
                const SizedBox(height: 8),
                IndicatorRow(label: 'EMA 21', value: analysis.ema21.toStringAsFixed(2), trend: analysis.trend21),
                const SizedBox(height: 8),
                IndicatorRow(label: 'EMA 50', value: analysis.ema50.toStringAsFixed(2), trend: analysis.trend50),
                const SizedBox(height: 8),
                IndicatorRow(label: 'EMA 200',value: analysis.ema200.toStringAsFixed(2),trend: analysis.trend200),
              ],
            ),
            loading: () => const _LoadingCard(height: 180),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 20),

          // ── Additional indicators
          Text('Additional Signals', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          _IndicatorGrid(items: const [
            {'label': 'RSI (14)',    'value': '58.4', 'status': 'Neutral'},
            {'label': 'MACD',        'value': '+0.024','status': 'Bullish'},
            {'label': 'Bollinger',   'value': 'Mid',  'status': 'Neutral'},
            {'label': 'Volume',      'value': '2.1x', 'status': 'High'},
          ]).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _DropdownSelector extends StatelessWidget {
  const _DropdownSelector({
    required this.value,
    required this.items,
    required this.onChanged,
    required this.label,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        dropdownColor: AppColors.surface,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
        items: items
            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bearish.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.bearish.withOpacity(0.3)),
      ),
      child: Text('Error: $message', style: const TextStyle(color: AppColors.bearish)),
    );
  }
}

class _IndicatorGrid extends StatelessWidget {
  const _IndicatorGrid({required this.items});
  final List<Map<String, String>> items;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: items.map((item) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(item['label']!, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              const SizedBox(height: 4),
              Text(item['value']!, style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
              Text(item['status']!, style: const TextStyle(color: AppColors.primary, fontSize: 11)),
            ],
          ),
        );
      }).toList(),
    );
  }
}
