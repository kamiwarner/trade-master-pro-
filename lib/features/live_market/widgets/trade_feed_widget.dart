import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TradeFeedWidget extends StatelessWidget {
  const TradeFeedWidget({super.key, required this.symbol});

  final String symbol;

  // TODO: Wire to BinanceService.subscribeTradeStream
  static final _trades = [
    {'price': '67,480.50', 'qty': '0.0421', 'time': '14:23:01', 'buy': true},
    {'price': '67,475.20', 'qty': '0.1200', 'time': '14:23:00', 'buy': false},
    {'price': '67,482.00', 'qty': '0.0832', 'time': '14:22:59', 'buy': true},
    {'price': '67,470.10', 'qty': '0.5500', 'time': '14:22:58', 'buy': false},
    {'price': '67,488.00', 'qty': '0.2100', 'time': '14:22:57', 'buy': true},
    {'price': '67,465.30', 'qty': '0.0320', 'time': '14:22:56', 'buy': false},
    {'price': '67,491.00', 'qty': '1.0000', 'time': '14:22:55', 'buy': true},
    {'price': '67,460.00', 'qty': '0.4412', 'time': '14:22:54', 'buy': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: const Row(
            children: [
              Expanded(
                child: Text('Price (USDT)',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
              Expanded(
                child: Text('Quantity',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
              Expanded(
                child: Text('Time',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ),

        // Feed
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: _trades.length,
            itemBuilder: (context, i) {
              final trade = _trades[i];
              final isBuy = trade['buy'] as bool;
              final color = isBuy ? AppColors.bullish : AppColors.bearish;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        trade['price'] as String,
                        style: TextStyle(
                          color: color, fontSize: 13, fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        trade['qty'] as String,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        trade['time'] as String,
                        textAlign: TextAlign.right,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
