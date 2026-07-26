# Trade Master — Flutter App

AI-powered trading intelligence app with Binance API integration, EMA Engine, Camera AI chart recognition, and live market data.

---

## Folder Structure

```
lib/
├── main.dart                          # App entry point
├── core/
│   ├── models/
│   │   ├── market_data.dart           # Ticker/price model
│   │   └── kline.dart                 # Candlestick model
│   ├── providers/
│   │   └── binance_provider.dart      # Riverpod providers (ticker, klines, WS streams)
│   ├── router/
│   │   └── app_router.dart            # GoRouter — all named routes
│   ├── services/
│   │   └── binance_service.dart       # Binance REST + WebSocket service
│   ├── shell/
│   │   └── main_shell.dart            # Bottom nav shell
│   └── theme/
│       └── app_theme.dart             # Dark theme + AppColors
│
├── features/
│   ├── auth/
│   │   ├── screens/login_screen.dart  # Login with email/password
│   │   └── widgets/gradient_logo.dart
│   │
│   ├── dashboard/
│   │   ├── screens/home_dashboard_screen.dart
│   │   └── widgets/
│   │       ├── ai_signal_banner.dart
│   │       ├── market_summary_card.dart
│   │       ├── portfolio_chart_card.dart
│   │       ├── quick_stats_row.dart
│   │       └── top_movers_list.dart
│   │
│   ├── ai_analysis/
│   │   ├── screens/ai_analysis_screen.dart
│   │   └── widgets/
│   │       ├── ai_insight_card.dart
│   │       ├── indicator_row.dart
│   │       └── signal_card.dart
│   │
│   ├── live_market/
│   │   ├── screens/live_market_screen.dart
│   │   └── widgets/
│   │       ├── candlestick_chart_card.dart
│   │       ├── order_book_widget.dart
│   │       └── trade_feed_widget.dart
│   │
│   ├── ema_engine/                    # Standalone EMA computation module
│   │   ├── models/ema_result.dart     # EmaAnalysis, TradeSignal, EmaTrend
│   │   ├── providers/ema_provider.dart
│   │   └── services/ema_calculator.dart  # Pure Dart EMA math
│   │
│   ├── camera_ai/                     # Chart image pattern recognition
│   │   ├── screens/camera_ai_screen.dart
│   │   └── services/camera_service.dart
│   │
│   ├── news/
│   │   ├── models/news_article.dart
│   │   └── screens/news_screen.dart
│   │
│   └── settings/
│       └── screens/settings_screen.dart
```

---

## Getting Started

### Prerequisites

- Flutter 3.10+
- Dart 3.0+
- Android Studio / Xcode

### Install & Run

```bash
# Install dependencies
flutter pub get

# Generate Riverpod / Retrofit code
flutter pub run build_runner build --delete-conflicting-outputs

# Run on device/emulator
flutter run
```

### Code Generation

This project uses:
- **Riverpod Generator** (`@riverpod` annotations)
- **Retrofit** (REST client generation)
- **Hive** (local DB adapters)

Re-run after modifying annotated files:
```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

---

## Binance API Integration

### Setup (Settings screen → Binance API)

1. Create API keys on [Binance](https://www.binance.com/en/my/settings/api-management)
2. Grant **Read Only** permissions (no withdrawals needed)
3. Enter keys in **Settings → Binance API**
4. Keys are stored via `flutter_secure_storage` (device keychain / Android Keystore)

### Connection modes

| Mode | Description |
|------|-------------|
| **Testnet** | Paper trading, no real funds |
| **Mainnet** | Live account data (read-only by default) |

### What's ready

| Feature | Status |
|---------|--------|
| REST: price ticker | ✅ Ready |
| REST: 24hr stats | ✅ Ready |
| REST: klines/candlesticks | ✅ Ready |
| REST: top movers | ✅ Ready |
| WebSocket: trade stream | ✅ Ready |
| WebSocket: kline stream | ✅ Ready |
| WebSocket: mini ticker | ✅ Ready |
| REST: account info (auth) | ⚠️ Needs HMAC-SHA256 signature |
| Order placement | 🔜 Add in `BinanceService` |

### Adding HMAC Signature (for authenticated endpoints)

```dart
import 'dart:convert';
import 'package:crypto/crypto.dart';

String sign(String queryString, String secret) {
  final key = utf8.encode(secret);
  final msg = utf8.encode(queryString);
  return Hmac(sha256, key).convert(msg).toString();
}
```

Add `crypto` to `pubspec.yaml`:
```yaml
  crypto: ^3.0.3
```

---

## EMA Engine

Pure Dart, zero dependencies.

```dart
import 'features/ema_engine/services/ema_calculator.dart';

final analysis = EmaCalculator.analyze(
  symbol: 'BTCUSDT',
  interval: '1h',
  closes: klines.map((k) => k.close).toList(),
);

print(analysis.overallSignal); // TradeSignal.buy / sell / hold
print(analysis.confidence);   // 0.0 – 1.0
print(analysis.isGoldenCross);
```

Default periods: **9, 21, 50, 200**

---

## Camera AI

Plug in any vision model inside `CameraService.analyzeImage()`:

- **Google ML Kit** — on-device, free
- **TensorFlow Lite** — custom chart model
- **OpenAI Vision** — GPT-4o with image input
- **Cloud Vision API** — Google/AWS/Azure

```dart
Future<PatternResult> analyzeImage(String imagePath) async {
  // Replace with real model call
  final result = await openAiVisionApi.analyze(imagePath);
  return PatternResult.fromApiResponse(result);
}
```

---

## Supported Screens

| Screen | Route | Description |
|--------|-------|-------------|
| Login | `/login` | Email/password + biometric |
| Home Dashboard | `/dashboard` | Portfolio, AI signal, market overview |
| AI Analysis | `/ai-analysis` | EMA breakdown + AI insight per symbol |
| Live Market | `/live-market` | Candlestick chart, order book, trade feed |
| Camera AI | `/camera-ai` | Capture/import chart → AI pattern detection |
| News | `/news` | Crypto news with sentiment filter |
| Settings | `/settings` | API keys, notifications, EMA config |

---

## Roadmap

- [ ] Paper trading order simulator
- [ ] Push notifications via FCM
- [ ] Custom EMA period configuration
- [ ] TradingView WebView embed
- [ ] Portfolio tracker with P&L history
- [ ] Social trading / copy-trade signals
- [ ] Widget (iOS/Android home screen ticker)
