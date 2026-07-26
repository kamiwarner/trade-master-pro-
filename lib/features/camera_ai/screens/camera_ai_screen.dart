import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../services/camera_service.dart';

class CameraAiScreen extends ConsumerStatefulWidget {
  const CameraAiScreen({super.key});

  @override
  ConsumerState<CameraAiScreen> createState() => _CameraAiScreenState();
}

class _CameraAiScreenState extends ConsumerState<CameraAiScreen> {
  final _cameraService = CameraService();
  bool _cameraReady = false;
  bool _analyzing = false;
  String? _result;
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final ok = await _cameraService.initialize();
    if (mounted) setState(() => _cameraReady = ok);
  }

  Future<void> _captureAndAnalyze() async {
    setState(() => _analyzing = true);
    final path = await _cameraService.takePicture();
    if (path != null && mounted) {
      setState(() => _imagePath = path);
      await Future.delayed(const Duration(seconds: 2)); // simulate AI analysis
      if (mounted) {
        setState(() {
          _analyzing = false;
          _result =
              'Chart pattern detected: Bull Flag\n\n'
              'Confidence: 84%\n'
              'Target: +12.5%\n'
              'Stop Loss: -4.2%\n'
              'Timeframe: 4H\n\n'
              'The chart shows a classic bull flag pattern with '
              'consolidation after a strong impulse move. Entry on '
              'breakout of the flag channel upper boundary.';
        });
      }
    } else if (mounted) {
      setState(() => _analyzing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    setState(() => _analyzing = true);
    final path = await _cameraService.pickFromGallery();
    if (path != null && mounted) {
      setState(() => _imagePath = path);
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() {
          _analyzing = false;
          _result = 'Head & Shoulders pattern detected.\nConfidence: 71%\nBearish reversal signal.';
        });
      }
    } else if (mounted) {
      setState(() => _analyzing = false);
    }
  }

  @override
  void dispose() {
    _cameraService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Camera AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded, color: AppColors.textSecondary),
            onPressed: () => _showHelpSheet(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Description banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.secondary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.secondary.withOpacity(0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.camera_enhance_rounded, color: AppColors.secondary, size: 22),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Point your camera at any trading chart to instantly identify patterns and get AI-powered trade signals.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(),

            const SizedBox(height: 20),

            // ── Camera preview area
            Container(
              height: 280,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.hardEdge,
              child: _imagePath != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(_imagePath!, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const _CameraPlaceholder()),
                        if (_analyzing)
                          Container(
                            color: Colors.black54,
                            child: const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(
                                    color: AppColors.primary,
                                    strokeWidth: 2,
                                  ),
                                  SizedBox(height: 14),
                                  Text('Analyzing pattern...',
                                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    )
                  : _analyzing
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                              SizedBox(height: 14),
                              Text('Analyzing...', style: TextStyle(color: AppColors.textMuted)),
                            ],
                          ),
                        )
                      : const _CameraPlaceholder(),
            ).animate().fadeIn(delay: 100.ms),

            const SizedBox(height: 16),

            // ── Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _cameraReady && !_analyzing ? _captureAndAnalyze : null,
                    icon: const Icon(Icons.camera_alt_rounded),
                    label: const Text('Capture'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: !_analyzing ? _pickFromGallery : null,
                    icon: const Icon(Icons.photo_library_rounded, color: AppColors.textSecondary),
                    label: const Text('Gallery', style: TextStyle(color: AppColors.textSecondary)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ).animate().fadeIn(delay: 150.ms),

            const SizedBox(height: 24),

            // ── AI Result
            if (_result != null) ...[
              Text('AI Analysis Result', style: Theme.of(context).textTheme.titleLarge)
                  .animate()
                  .fadeIn(),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary.withOpacity(0.10), AppColors.card],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 16),
                        SizedBox(width: 8),
                        Text('Pattern Recognition',
                            style: TextStyle(
                                color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const Divider(height: 20, color: AppColors.border),
                    Text(
                      _result!,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13, height: 1.7),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 42),
                              textStyle: const TextStyle(fontSize: 13),
                            ),
                            child: const Text('Apply Signal'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: () => setState(() {
                            _result = null;
                            _imagePath = null;
                          }),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Clear', style: TextStyle(color: AppColors.textSecondary)),
                        ),
                      ],
                    ),
                  ],
                ),
              ).animate().fadeIn().slideY(begin: 0.05, end: 0),
            ],

            // ── Supported patterns
            if (_result == null) ...[
              Text('Supported Patterns', style: Theme.of(context).textTheme.titleLarge)
                  .animate()
                  .fadeIn(delay: 200.ms),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  'Head & Shoulders', 'Bull Flag', 'Bear Flag',
                  'Double Top', 'Double Bottom', 'Triangle',
                  'Cup & Handle', 'Wedge', 'Channel',
                ].map((p) => _PatternChip(label: p)).toList(),
              ).animate().fadeIn(delay: 250.ms),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('How to use Camera AI',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
            SizedBox(height: 12),
            Text(
              '1. Capture or import a screenshot of any chart\n'
              '2. The AI will detect classic chart patterns\n'
              '3. Review the confidence score and trade signal\n'
              '4. Apply the signal to your watchlist',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.7),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _CameraPlaceholder extends StatelessWidget {
  const _CameraPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.add_a_photo_outlined, color: AppColors.textMuted, size: 48),
        SizedBox(height: 12),
        Text('Capture or import a chart image',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
      ],
    );
  }
}

class _PatternChip extends StatelessWidget {
  const _PatternChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
    );
  }
}
