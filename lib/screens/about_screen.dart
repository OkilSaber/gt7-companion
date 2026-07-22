import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  bool _refreshingDealer = false;
  bool _refreshingAll = false;

  Future<void> _launchGitHub() async {
    final uri = Uri.parse('https://github.com/OkilSaber');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Fallback: try in-app browser
      try {
        await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      } catch (_) {
        // Could not launch URL
      }
    }
  }

  Future<void> _onRefreshDealer(AppProvider provider) async {
    setState(() => _refreshingDealer = true);
    await provider.refreshDealerData();
    if (mounted) setState(() => _refreshingDealer = false);
  }

  Future<void> _onRefreshAll(AppProvider provider) async {
    setState(() => _refreshingAll = true);
    await provider.refreshAll();
    if (mounted) setState(() => _refreshingAll = false);
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '—';
    return DateFormat('MMM d, yyyy HH:mm').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('ABOUT'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
            children: [
              _authorCard(provider),
              const SizedBox(height: 16),
              _notificationsCard(provider),
              const SizedBox(height: 16),
              _statsCard(provider),
              const SizedBox(height: 16),
              _cacheCard(provider),
              const SizedBox(height: 32),
              _versionFooter(),
            ],
          ),
        );
      },
    );
  }

  Widget _authorCard(AppProvider provider) {
    return GlassCard(
      borderColor: AppColors.neonPurple.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AUTHOR',
            style: TextStyle(
              color: Color(0xFF888899),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Text(
                'Made by ',
                style: TextStyle(color: Color(0xFFBBBBCC), fontSize: 14),
              ),
              GlowText(
                'Okil',
                glowColor: AppColors.neonPurple,
                glowRadius: 8,
                style: TextStyle(
                  color: AppColors.neonPurple,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _launchGitHub,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.neonPurple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.neonPurple.withValues(alpha: 0.35), width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.code_rounded, color: AppColors.neonPurple.withValues(alpha: 0.9), size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'OkilSaber on GitHub',
                    style: TextStyle(
                      color: AppColors.neonPurple,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.open_in_new_rounded, color: AppColors.neonPurple.withValues(alpha: 0.6), size: 14),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notificationsCard(AppProvider provider) {
    return GlassCard(
      borderColor: AppColors.neonGreen.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'NOTIFICATIONS',
            style: TextStyle(
              color: Color(0xFF888899),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Alert me when a car I don\'t own becomes available (checked in the background every 12h).',
            style: TextStyle(color: Color(0xFF666680), fontSize: 11, height: 1.4),
          ),
          const SizedBox(height: 8),
          _notifToggle(
            icon: Icons.garage_rounded,
            label: 'Used Cars',
            value: provider.usedNotifications,
            color: AppColors.neonPurple,
            onChanged: provider.setUsedNotifications,
          ),
          _notifToggle(
            icon: Icons.auto_awesome_rounded,
            label: 'Legend Cars',
            value: provider.legendNotifications,
            color: AppColors.neonOrange,
            onChanged: provider.setLegendNotifications,
          ),
        ],
      ),
    );
  }

  Widget _notifToggle({
    required IconData icon,
    required String label,
    required bool value,
    required Color color,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFFBBBBCC),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          thumbColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? color
                : const Color(0xFF888899),
          ),
          trackColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? color.withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.08),
          ),
          trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        ),
      ],
    );
  }

  Widget _statsCard(AppProvider provider) {
    return GlassCard(
      borderColor: AppColors.neonCyan.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'STATS',
            style: TextStyle(
              color: Color(0xFF888899),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          _statRow(Icons.update_rounded, 'Last Updated', _formatDate(provider.lastUpdated), AppColors.neonCyan),
          const SizedBox(height: 10),
          _statRow(Icons.directions_car_rounded, 'Cars in Collection', '${provider.totalCount}', AppColors.neonPurple),
        ],
      ),
    );
  }

  Widget _statRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: const TextStyle(color: Color(0xFF888899), fontSize: 13),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  Widget _cacheCard(AppProvider provider) {
    return GlassCard(
      borderColor: AppColors.neonPink.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CACHE',
            style: TextStyle(
              color: Color(0xFF888899),
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          _gradientButton(
            label: 'Refresh Dealer Data',
            icon: Icons.store_rounded,
            loading: _refreshingDealer,
            gradientColors: [AppColors.neonPurple, AppColors.neonCyan],
            onTap: _refreshingDealer || _refreshingAll ? null : () => _onRefreshDealer(provider),
          ),
          const SizedBox(height: 10),
          _gradientButton(
            label: 'Refresh All Data',
            icon: Icons.refresh_rounded,
            loading: _refreshingAll,
            gradientColors: [AppColors.neonCyan, AppColors.neonPurple],
            onTap: _refreshingDealer || _refreshingAll ? null : () => _onRefreshAll(provider),
          ),
        ],
      ),
    );
  }

  Widget _gradientButton({
    required String label,
    required IconData icon,
    required bool loading,
    required List<Color> gradientColors,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                gradientColors[0].withValues(alpha: 0.25),
                gradientColors[1].withValues(alpha: 0.15),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: gradientColors[0].withValues(alpha: 0.4), width: 1),
          ),
          child: loading
              ? Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: gradientColors[0],
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: gradientColors[0], size: 18),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: TextStyle(
                        color: gradientColors[0],
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _versionFooter() {
    return Center(
      child: Text(
        'v1.0.0',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.2),
          fontSize: 12,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
