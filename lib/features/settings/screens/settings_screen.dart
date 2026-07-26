import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_theme.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _pushNotifications = true;
  bool _priceAlerts = true;
  bool _newsAlerts = false;
  bool _biometricAuth = false;
  String _defaultInterval = '1h';
  String _currency = 'USD';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        children: [
          // ── Profile card
          _ProfileCard().animate().fadeIn(),
          const SizedBox(height: 24),

          // ── Binance API
          _SectionHeader(title: 'Binance API').animate().fadeIn(delay: 50.ms),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.key_rounded,
            iconColor: AppColors.accent,
            title: 'API Key',
            subtitle: 'Not configured',
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () => _showApiKeySheet(context),
          ).animate().fadeIn(delay: 80.ms),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.lock_outline_rounded,
            iconColor: AppColors.accent,
            title: 'API Secret',
            subtitle: 'Not configured',
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () => _showApiKeySheet(context),
          ).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.wifi_rounded,
            iconColor: AppColors.secondary,
            title: 'Connection Mode',
            subtitle: 'Testnet (paper trading)',
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () {},
          ).animate().fadeIn(delay: 120.ms),

          const SizedBox(height: 24),

          // ── Trading preferences
          _SectionHeader(title: 'Trading Preferences').animate().fadeIn(delay: 150.ms),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.timer_rounded,
            iconColor: AppColors.primary,
            title: 'Default Interval',
            subtitle: _defaultInterval,
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () => _showIntervalPicker(context),
          ).animate().fadeIn(delay: 170.ms),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.currency_exchange_rounded,
            iconColor: AppColors.primary,
            title: 'Display Currency',
            subtitle: _currency,
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () {},
          ).animate().fadeIn(delay: 190.ms),

          const SizedBox(height: 24),

          // ── Notifications
          _SectionHeader(title: 'Notifications').animate().fadeIn(delay: 220.ms),
          const SizedBox(height: 10),
          _SwitchTile(
            icon: Icons.notifications_rounded,
            iconColor: AppColors.secondary,
            title: 'Push Notifications',
            subtitle: 'Trade signals and alerts',
            value: _pushNotifications,
            onChanged: (v) => setState(() => _pushNotifications = v),
          ).animate().fadeIn(delay: 240.ms),
          const SizedBox(height: 8),
          _SwitchTile(
            icon: Icons.price_change_rounded,
            iconColor: AppColors.bullish,
            title: 'Price Alerts',
            subtitle: 'Breakout and support levels',
            value: _priceAlerts,
            onChanged: (v) => setState(() => _priceAlerts = v),
          ).animate().fadeIn(delay: 260.ms),
          const SizedBox(height: 8),
          _SwitchTile(
            icon: Icons.newspaper_rounded,
            iconColor: AppColors.accent,
            title: 'News Alerts',
            subtitle: 'High-impact crypto news',
            value: _newsAlerts,
            onChanged: (v) => setState(() => _newsAlerts = v),
          ).animate().fadeIn(delay: 280.ms),

          const SizedBox(height: 24),

          // ── Security
          _SectionHeader(title: 'Security').animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 10),
          _SwitchTile(
            icon: Icons.fingerprint_rounded,
            iconColor: AppColors.primary,
            title: 'Biometric Login',
            subtitle: 'Face ID / Fingerprint',
            value: _biometricAuth,
            onChanged: (v) => setState(() => _biometricAuth = v),
          ).animate().fadeIn(delay: 320.ms),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.lock_reset_rounded,
            iconColor: AppColors.bearish,
            title: 'Change PIN',
            subtitle: '6-digit security PIN',
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () {},
          ).animate().fadeIn(delay: 340.ms),

          const SizedBox(height: 24),

          // ── AI Engine
          _SectionHeader(title: 'AI & EMA Engine').animate().fadeIn(delay: 360.ms),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.psychology_rounded,
            iconColor: AppColors.primary,
            title: 'EMA Periods',
            subtitle: '9 · 21 · 50 · 200',
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () {},
          ).animate().fadeIn(delay: 380.ms),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.tune_rounded,
            iconColor: AppColors.secondary,
            title: 'AI Sensitivity',
            subtitle: 'Balanced (default)',
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () {},
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: 24),

          // ── About
          _SectionHeader(title: 'About').animate().fadeIn(delay: 420.ms),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            iconColor: AppColors.textMuted,
            title: 'Version',
            subtitle: '1.0.0 (build 1)',
            onTap: () {},
          ).animate().fadeIn(delay: 440.ms),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            iconColor: AppColors.textMuted,
            title: 'Privacy Policy',
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () {},
          ).animate().fadeIn(delay: 460.ms),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.description_outlined,
            iconColor: AppColors.textMuted,
            title: 'Terms of Service',
            trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            onTap: () {},
          ).animate().fadeIn(delay: 480.ms),

          const SizedBox(height: 24),

          // ── Sign out
          ElevatedButton(
            onPressed: () => context.go(AppRoutes.login),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.bearish.withOpacity(0.15),
              foregroundColor: AppColors.bearish,
              minimumSize: const Size(double.infinity, 52),
              side: BorderSide(color: AppColors.bearish.withOpacity(0.3)),
              elevation: 0,
            ),
            child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w600)),
          ).animate().fadeIn(delay: 500.ms),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showApiKeySheet(BuildContext context) {
    final keyCtrl = TextEditingController();
    final secretCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Binance API Credentials',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text(
              'Keys are stored securely using device-level encryption. '
              'Use Read Only keys for safety.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: keyCtrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(labelText: 'API Key'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: secretCtrl,
              obscureText: true,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(labelText: 'API Secret'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // TODO: ref.read(binanceServiceProvider).saveApiCredentials(keyCtrl.text, secretCtrl.text)
                Navigator.pop(context);
              },
              child: const Text('Save Credentials'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showIntervalPicker(BuildContext context) {
    const intervals = ['1m', '5m', '15m', '1h', '4h', '1d', '1w'];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Default Interval',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
          ),
          ...intervals.map((i) => ListTile(
                title: Text(i, style: const TextStyle(color: AppColors.textPrimary)),
                trailing: _defaultInterval == i
                    ? const Icon(Icons.check_rounded, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() => _defaultInterval = i);
                  Navigator.pop(context);
                },
              )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withOpacity(0.12), AppColors.card],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.person_rounded, color: Colors.black, size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Trader',
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w700)),
                SizedBox(height: 2),
                Text('trader@trademaster.app',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.circle, color: AppColors.bullish, size: 8),
                  SizedBox(width: 6),
                  Text('Connected · Testnet', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ]),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: AppColors.textMuted),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 3, height: 14, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(title.toUpperCase(),
            style: const TextStyle(
                color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
                Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
            inactiveThumbColor: AppColors.textMuted,
            inactiveTrackColor: AppColors.surfaceElevated,
          ),
        ],
      ),
    );
  }
}
