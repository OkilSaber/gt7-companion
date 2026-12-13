import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/gt_data.dart';
import '../providers/app_provider.dart';
import '../theme/hud_theme.dart';
import '../utils/format.dart';
import '../widgets/hud_widgets.dart';
import 'dealer_cars_screen.dart' show DealerSection;

/// Opens the detail page of a dealer car with a short fade (instant when the
/// OS asks for reduced motion).
Future<void> openCarDetail(
  BuildContext context, {
  required CarEntry car,
  required DealerSection section,
  required int daysElapsed,
}) {
  final duration = Hud.motion(context, 220);
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      pageBuilder: (_, __, ___) =>
          CarDetailScreen(car: car, section: section, daysElapsed: daysElapsed),
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}

class CarDetailScreen extends StatelessWidget {
  final CarEntry car;
  final DealerSection section;
  final int daysElapsed;

  const CarDetailScreen({
    super.key,
    required this.car,
    required this.section,
    required this.daysElapsed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final owned = context.select<AppProvider, bool>((p) => p.isOwned(car.carid));
    final departure = Departure.of(car, daysElapsed);
    final sectionName = section == DealerSection.used ? l10n.sectionUsed : l10n.sectionLegend;
    final media = MediaQuery.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Hero(
              car: car,
              topInset: media.padding.top,
              caption: '$sectionName · ${regionCode(l10n, car.region)}',
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(Hud.gutter, 18, Hud.gutter, 24),
            sliver: SliverList.list(
              children: [
                Text(car.manufacturer.toUpperCase(), style: Hud.label(size: 11.5)),
                const SizedBox(height: 4),
                Text(car.fullName, style: Hud.heading(28)),
                const SizedBox(height: 16),
                _InfoGrid(car: car, departure: departure, l10n: l10n),
                if (car.engineSwap != null || car.rewardCar != null || car.lotteryCar != null) ...[
                  const SizedBox(height: 12),
                  _ExtrasCard(car: car, l10n: l10n),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(Hud.gutter, 8, Hud.gutter, 16),
        child: HudButton(
          label: owned ? l10n.ownedRemove : l10n.markOwned,
          filled: !owned,
          icon: owned ? Icons.check_circle_rounded : null,
          onPressed: () => context.read<AppProvider>().toggleOwned(car.carid),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final CarEntry car;
  final double topInset;
  final String caption;

  const _Hero({required this.car, required this.topInset, required this.caption});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Container(
      height: 300 + topInset,
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, 0.5),
          radius: 0.9,
          colors: [Color(0xFF202722), Hud.background],
          stops: [0, 0.72],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            top: topInset + 40,
            child: Center(
              child: CarImage(url: car.imageUrl, width: width - 24, height: 220),
            ),
          ),
          Positioned(
            top: topInset + 4,
            left: 4,
            right: 4,
            child: Row(
              children: [
                const BackButton(color: Hud.text),
                Expanded(
                  child: Text(
                    caption.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: Hud.label(),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          // Thin accent horizon under the car.
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0x00C6FF3D), Color(0x66C6FF3D), Color(0x00C6FF3D)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  final CarEntry car;
  final Departure? departure;
  final AppLocalizations l10n;

  const _InfoGrid({required this.car, required this.departure, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final d = departure;
    final days = d == null ? null : (d.isLastDay ? 0 : d.min);
    final urgency = days == null || days >= 3 ? Hud.text : Hud.urgencyColor(days);
    final stock = car.isSoldOut
        ? l10n.stockSoldOut
        : car.isLimited
            ? l10n.stockLimited
            : l10n.stockNormal;

    Widget cell(String label, Widget value) => Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: Hud.label()),
              const SizedBox(height: 6),
              value,
            ],
          ),
        );

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Hud.border),
        borderRadius: BorderRadius.circular(Hud.radiusM),
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: cell(
                    l10n.price,
                    FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l10n.creditsAmount(formatCredits(l10n.localeName, car.credits)),
                        style: Hud.mono(22),
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, color: Hud.border),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        ArcGauge(
                          // A week maps to the full arc; the last day keeps a
                          // sliver so the gauge never reads as empty.
                          value: days == null ? 0 : (days == 0 ? 0.04 : days / 7),
                          color: urgency,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.departure.toUpperCase(), style: Hud.label()),
                              const SizedBox(height: 4),
                              Semantics(
                                label: days == null ? null : l10n.daysLeft(days),
                                excludeSemantics: days != null,
                                child: FittedBox(
                                  alignment: Alignment.centerLeft,
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    (daysChipLabel(l10n, d) ?? '—').toUpperCase(),
                                    style: Hud.mono(20, color: urgency),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Hud.border),
          SizedBox(
            width: double.infinity,
            child: cell(
              l10n.stock,
              Text.rich(
                TextSpan(
                  text: stock,
                  children: [
                    if (car.isNew)
                      TextSpan(
                        text: ' · ${l10n.stateNew}',
                        style: const TextStyle(color: Hud.accent),
                      ),
                  ],
                ),
                style: Hud.body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExtrasCard extends StatelessWidget {
  final CarEntry car;
  final AppLocalizations l10n;
  const _ExtrasCard({required this.car, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[
      if (car.engineSwap != null)
        (Icons.settings_outlined, l10n.engineSwap, car.engineSwap!.engineName),
      if (car.rewardCar != null)
        (Icons.emoji_events_outlined, l10n.reward, rewardLabel(l10n, car.rewardCar!)),
      if (car.lotteryCar != null)
        (Icons.confirmation_number_outlined, l10n.lottery, l10n.lotteryTicket(car.lotteryCar!)),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Hud.border),
        borderRadius: BorderRadius.circular(Hud.radiusM),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: Hud.border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(rows[i].$1, size: 18, color: Hud.muted),
                  const SizedBox(width: 10),
                  Text(rows[i].$2.toUpperCase(), style: Hud.label()),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      rows[i].$3,
                      textAlign: TextAlign.end,
                      style: Hud.body,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
