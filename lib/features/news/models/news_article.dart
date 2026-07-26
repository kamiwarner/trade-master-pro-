import 'package:equatable/equatable.dart';

enum NewsSentiment { bullish, bearish, neutral }

class NewsArticle extends Equatable {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.source,
    required this.publishedAt,
    required this.url,
    required this.sentiment,
    this.imageUrl,
    this.relatedSymbols = const [],
  });

  final String id;
  final String title;
  final String summary;
  final String source;
  final DateTime publishedAt;
  final String url;
  final NewsSentiment sentiment;
  final String? imageUrl;
  final List<String> relatedSymbols;

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? json['description'] as String? ?? '',
      source: json['source'] as String? ?? '',
      publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? '') ?? DateTime.now(),
      url: json['url'] as String? ?? '',
      sentiment: _parseSentiment(json['sentiment'] as String?),
      imageUrl: json['imageUrl'] as String?,
      relatedSymbols: (json['relatedSymbols'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  static NewsSentiment _parseSentiment(String? s) {
    switch (s?.toLowerCase()) {
      case 'bullish':
        return NewsSentiment.bullish;
      case 'bearish':
        return NewsSentiment.bearish;
      default:
        return NewsSentiment.neutral;
    }
  }

  String get timeAgo {
    final diff = DateTime.now().difference(publishedAt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  List<Object?> get props => [id, title, publishedAt];
}
