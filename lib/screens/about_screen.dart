import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../theme/hud_theme.dart';
import '../utils/format.dart';
import '../widgets/hud_widgets.dart';

/// Opens the settings / about screen (from the gear icon of the Pit board and
/// Garage headers).
Future<void> openSettings(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen()));

/// Languages offered in Settings: null follows the system. Names are
/// autonyms, so they are deliberately not translated.
const languageOptions = <(String?, String)>[
  (null, ''),
  ('en', 'English'),
  ('fr', 'Français'),
  ('es', 'Español'),
  ('de', 'Deutsch'),
  ('it', 'Italiano'),
  ('ja', '日本語'),
  ('pt', 'Português'),
];

String languageName(AppLocalizations l10n, String? code) {
  for (final (c, name) in languageOptions) {
    if (c == code && c != null) return name;
  }
  return l10n.languageSystem;
}

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  static final _githubUrl = Uri.parse('https://github.com/OkilSaber');
  static final _dataSourceUrl = Uri.parse('https://github.com/ddm999/gt7info');

  bool _refreshingDealer = false;
  bool _refreshingAll = false;

  Future<void> _launch(Uri uri) async {
    // launchUrl usually reports failure by returning false rather than
    // throwing, so check the result before falling back.
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!launched) {
      try {
        launched = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      } catch (_) {}
    }
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).linkOpenError)),
      );
    }
  }

  Future<void> _run(Future<void> Function() action, void Function(bool) setBusy) async {
    setState(() => setBusy(true));
    try {
      await action();
    } finally {
      if (mounted) setState(() => setBusy(false));
    }
  }

  Future<void> _pickLanguage(AppProvider provider) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<(String?,)>(
      context: context,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Hud.gutter, 0, Hud.gutter, 8),
                child: Text(l10n.languageSection, style: Hud.heading(18)),
              ),
              for (final (code, name) in languageOptions)
                _OptionRow(
                  label: code == null ? l10n.languageSystem : name,
                  selected: provider.localeCode == code,
                  onTap: () => Navigator.pop(context, (code,)),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked != null) provider.setLocaleCode(picked.$1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = context.watch<AppProvider>();
    final last = provider.lastUpdated;
    final lastText = last == null
        ? l10n.never
        : DateFormat.yMMMd(l10n.localeName).add_Hm().format(last.toLocal());
    String count(int v) => formatCredits(l10n.localeName, v);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Hud.gutter, 8, Hud.gutter, 32),
        children: [
          _SectionLabel(l10n.notificationsSection),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(l10n.notificationsDescription, style: Hud.sub.copyWith(fontSize: 13)),
          ),
          _Card(children: [
            _SwitchRow(
              icon: Icons.directions_car_outlined,
              label: l10n.notifUsed,
              value: provider.usedNotifications,
              onChanged: provider.setUsedNotifications,
            ),
            _SwitchRow(
              icon: Icons.workspace_premium_outlined,
              label: l10n.notifLegend,
              value: provider.legendNotifications,
              onChanged: provider.setLegendNotifications,
            ),
          ]),
          _SectionLabel(l10n.languageSection),
          _Card(children: [
            _TapRow(
              icon: Icons.translate_rounded,
              label: l10n.languageSection,
              value: languageName(l10n, provider.localeCode),
              onTap: () => _pickLanguage(provider),
            ),
          ]),
          _SectionLabel(l10n.dataSection),
          _Card(children: [
            _ValueRow(label: l10n.lastUpdated, value: lastText),
            _ValueRow(label: l10n.catalogSize, value: count(provider.totalCount)),
            _ValueRow(label: l10n.ownedCars, value: count(provider.ownedCount)),
          ]),
          const SizedBox(height: 12),
          HudButton(
            label: l10n.refreshDealer,
            filled: false,
            icon: Icons.refresh_rounded,
            busy: _refreshingDealer,
            onPressed: () => _run(provider.refreshDealerData, (v) => _refreshingDealer = v),
          ),
          const SizedBox(height: 8),
          HudButton(
            label: l10n.refreshAll,
            filled: false,
            icon: Icons.cloud_sync_outlined,
            busy: _refreshingAll,
            onPressed: () => _run(provider.refreshAll, (v) => _refreshingAll = v),
          ),
          _SectionLabel(l10n.aboutSection),
          _Card(children: [
            _ValueRow(label: l10n.madeBy('Okil'), value: ''),
            _TapRow(
              icon: Icons.code_rounded,
              label: l10n.githubProfile,
              trailingIcon: Icons.open_in_new_rounded,
              onTap: () => _launch(_githubUrl),
            ),
            _TapRow(
              icon: Icons.dataset_outlined,
              label: l10n.dataSource,
              trailingIcon: Icons.open_in_new_rounded,
              onTap: () => _launch(_dataSourceUrl),
            ),
            _TapRow(
              icon: Icons.description_outlined,
              label: l10n.licenses,
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Text(l10n.dataSourceNote, style: Hud.sub),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 8),
        child: Semantics(header: true, child: Text(text.toUpperCase(), style: Hud.label())),
      );
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Hud.surface,
        border: Border.all(color: Hud.border),
        borderRadius: BorderRadius.circular(Hud.radiusM),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: Hud.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({required this.icon, required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Hud.muted),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: Hud.body)),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}

class _TapRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final IconData trailingIcon;
  final VoidCallback onTap;

  const _TapRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.trailingIcon = Icons.chevron_right_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Hud.muted),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: Hud.body)),
              if (value != null) ...[
                Text(value!, style: Hud.body.copyWith(color: Hud.textSecondary)),
                const SizedBox(width: 6),
              ],
              Icon(trailingIcon, size: 18, color: Hud.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  final String label;
  final String value;
  const _ValueRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(child: Text(label, style: Hud.body)),
            if (value.isNotEmpty) Text(value, style: Hud.mono(13, color: Hud.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionRow({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Hud.gutter, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: Hud.body.copyWith(color: selected ? Hud.accent : Hud.text),
                  ),
                ),
                if (selected) const Icon(Icons.check_rounded, color: Hud.accent, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
