import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class OrderBookWidget extends StatelessWidget {
  const OrderBookWidget({super.key, required this.symbol});

  final String symbol;

  // TODO: Wire to BinanceService.subscribeTradeStream for live order book
  static final _asks = [
    ['67,520.00', '0.8421'],
    ['67,515.40', '1.2300'],
    ['67,508.10', '0.5512'],
    ['67,500.00', '3.1100'],
    ['67,492.30', '0.9800'],
  ];

  static final _bids = [
    ['67,420.00', '2.1400'],
    ['67,410.50', '0.7623'],
    ['67,400.00', '1.5500'],
    ['67,390.20', '0.4321'],
    ['67,380.00', '2.8800'],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Headers
          Row(
            children: const [
              Expanded(
                child: Text('Price (USDT)',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
              ),
              Text('Amount (BTC)',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 8),

          // Asks (sell orders)
          ...List.generate(_asks.length, (i) {
            final row = _asks[i];
            return _OrderRow(
              price: row[0],
              amount: row[1],
              isBid: false,
              depth: (i + 1) / _asks.length,
            );
          }),

          // Spread
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.border),
                bottom: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text('Spread: ',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                Text('\$100.00  (0.15%)',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),

          // Bids (buy orders)
          ...List.generate(_bids.length, (i) {
            final row = _bids[i];
            return _OrderRow(
              price: row[0],
              amount: row[1],
              isBid: true,
              depth: (i + 1) / _bids.length,
            );
          }),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({
    required this.price,
    required this.amount,
    required this.isBid,
    required this.depth,
  });

  final String price;
  final String amount;
  final bool isBid;
  final double depth;

  @override
  Widget build(BuildContext context) {
    final color = isBid ? AppColors.bullish : AppColors.bearish;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: Stack(
        children: [
          // Depth bar
          Positioned.fill(
            child: FractionallySizedBox(
              widthFactor: depth,
              alignment: Alignment.centerRight,
              child: Container(
                decoration: BoxDecoration(
                  color: color.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          // Row content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    price,
                    style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ),
                Text(
                  amount,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
