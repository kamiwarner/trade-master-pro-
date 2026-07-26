import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../models/news_article.dart';

// TODO: Wire to a real crypto news API (CryptoPanic, NewsAPI, Binance News)
final newsProvider = FutureProvider<List<NewsArticle>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 800));
  return _mockArticles;
});

final _mockArticles = [
  NewsArticle(
    id: '1',
    title: 'Bitcoin Breaks \$68K — Is ATH in Sight?',
    summary:
        'Bitcoin surged past \$68,000 for the first time in months as ETF inflows accelerate. Analysts are eyeing the all-time high at \$73,700 as the next resistance level.',
    source: 'CoinDesk',
    publishedAt: DateTime.now().subtract(const Duration(minutes: 18)),
    url: 'https://www.coindesk.com',
    sentiment: NewsSentiment.bullish,
    relatedSymbols: ['BTCUSDT'],
  ),
  NewsArticle(
    id: '2',
    title: 'Ethereum Layer-2 Activity Hits Record High',
    summary:
        'Optimism and Arbitrum processed over 8 million transactions in a single day, a new milestone for Ethereum scalability.',
    source: 'The Block',
    publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
    url: 'https://www.theblock.co',
    sentiment: NewsSentiment.bullish,
    relatedSymbols: ['ETHUSDT'],
  ),
  NewsArticle(
    id: '3',
    title: 'Binance Faces Regulatory Pressure in Three New Markets',
    summary:
        'Regulatory bodies in France, the Netherlands, and India have issued formal inquiries to Binance over compliance matters.',
    source: 'Reuters',
    publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
    url: 'https://www.reuters.com',
    sentiment: NewsSentiment.bearish,
    relatedSymbols: ['BNBUSDT'],
  ),
  NewsArticle(
    id: '4',
    title: 'Solana DeFi TVL Surpasses \$8 Billion',
    summary:
        'Total value locked in Solana DeFi protocols hit a new high, boosted by Jupiter DEX volumes and meme coin activity.',
    source: 'DeFiLlama',
    publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
    url: 'https://defillama.com',
    sentiment: NewsSentiment.bullish,
    relatedSymbols: ['SOLUSDT'],
  ),
  NewsArticle(
    id: '5',
    title: 'Fed Signals No Rate Cuts Until Late 2025',
    summary:
        'Federal Reserve minutes suggest interest rates will remain elevated, causing short-term risk-asset selling pressure.',
    source: 'Bloomberg',
    publishedAt: DateTime.now().subtract(const Duration(hours: 12)),
    url: 'https://www.bloomberg.com',
    sentiment: NewsSentiment.bearish,
    relatedSymbols: [],
  ),
];

class NewsScreen extends ConsumerStatefulWidget {
  const NewsScreen({super.key});

  @override
  ConsumerState<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends ConsumerState<NewsScreen> {
  NewsSentiment? _filter;

  @override
  Widget build(BuildContext context) {
    final newsAsync = ref.watch(newsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Crypto News'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            onPressed: () => ref.invalidate(newsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Sentiment filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  color: AppColors.primary,
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Bullish',
                  color: AppColors.bullish,
                  selected: _filter == NewsSentiment.bullish,
                  onTap: () => setState(
                      () => _filter = _filter == NewsSentiment.bullish ? null : NewsSentiment.bullish),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Bearish',
                  color: AppColors.bearish,
                  selected: _filter == NewsSentiment.bearish,
                  onTap: () => setState(
                      () => _filter = _filter == NewsSentiment.bearish ? null : NewsSentiment.bearish),
                ),
              ],
            ),
          ),

          // ── News list
          Expanded(
            child: newsAsync.when(
              data: (articles) {
                final filtered = _filter == null
                    ? articles
                    : articles.where((a) => a.sentiment == _filter).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.newspaper_rounded, color: AppColors.textMuted, size: 48),
                        SizedBox(height: 12),
                        Text('No articles found', style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  physics: const BouncingScrollPhysics(),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) =>
                      _ArticleCard(article: filtered[i]).animate().fadeIn(delay: (i * 60).ms),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
              ),
              error: (e, _) => Center(
                child: Text('Failed to load news: $e',
                    style: const TextStyle(color: AppColors.bearish)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({required this.article});

  final NewsArticle article;

  Color get _sentimentColor {
    switch (article.sentiment) {
      case NewsSentiment.bullish:
        return AppColors.bullish;
      case NewsSentiment.bearish:
        return AppColors.bearish;
      case NewsSentiment.neutral:
        return AppColors.neutral;
    }
  }

  String get _sentimentLabel {
    switch (article.sentiment) {
      case NewsSentiment.bullish:
        return 'Bullish';
      case NewsSentiment.bearish:
        return 'Bearish';
      case NewsSentiment.neutral:
        return 'Neutral';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final uri = Uri.tryParse(article.url);
        if (uri != null && await canLaunchUrl(uri)) {
          launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Source + time + sentiment
            Row(
              children: [
                Container(
                  width: 4,
                  height: 14,
                  decoration: BoxDecoration(
                    color: _sentimentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(article.source,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500)),
                const SizedBox(width: 6),
                Text('·', style: const TextStyle(color: AppColors.textMuted)),
                const SizedBox(width: 6),
                Text(article.timeAgo,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _sentimentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _sentimentLabel,
                    style: TextStyle(color: _sentimentColor, fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Title
            Text(
              article.title,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
            ),
            const SizedBox(height: 6),

            // Summary
            Text(
              article.summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
            ),

            // Related symbols
            if (article.relatedSymbols.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: article.relatedSymbols
                    .map((s) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            s.replaceAll('USDT', ''),
                            style: const TextStyle(
                                color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w600),
                          ),
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color.withOpacity(0.5) : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
