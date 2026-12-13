import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/gt_data.dart';
import '../providers/app_provider.dart';
import '../theme/hud_theme.dart';
import '../utils/format.dart';
import '../widgets/dealer_car_row.dart';
import '../widgets/hud_widgets.dart';
import 'about_screen.dart';
import 'car_detail_screen.dart';
import 'dealer_cars_screen.dart';

/// A car the user could still buy, with its departure estimate.
@immutable
class PitBoardEntry {
  final CarEntry car;
  final DealerSection section;
  final Departure departure;
  final int daysElapsed;

  const PitBoardEntry(this.car, this.section, this.departure, this.daysElapsed);

  /// Days left used for ranking and color: 0 on the last day.
  int get urgency => departure.isLastDay ? 0 : departure.min;
}

@immutable
class PitBoardData {
  /// Every available, not-owned car, most urgent first.
  final List<PitBoardEntry> ranked;

  /// Cars leaving within 48 hours (2 days or less), most urgent first. The
  /// hero is part of it when it qualifies.
  final List<PitBoardEntry> leaving;

  const PitBoardData(this.ranked, this.leaving);

  PitBoardEntry? get hero => ranked.isEmpty ? null : ranked.first;

  /// Σ of the prices of every car in [leaving].
  int get leavingTotal => leaving.fold(0, (sum, e) => sum + e.car.credits);

  /// Rows under the hero: the rest of the 48h list, or - when nothing leaves
  /// that soon - the next few departures.
  List<PitBoardEntry> get rows =>
      leaving.isNotEmpty ? leaving.skip(1).toList() : ranked.skip(1).take(5).toList();
}

/// Builds the Pit board from the dealer feed: excludes owned and sold-out
/// cars, dedupes cars listed in both dealers, and sorts by urgency (then the
/// longer estimate last, then the most expensive first, then name).
PitBoardData computePitBoard(GtData data, DateTime now, bool Function(String carid) isOwned) {
  final byId = <String, PitBoardEntry>{};
  for (final section in DealerSection.values) {
    final s = section.of(data)!;
    final elapsed = s.daysSinceUpdate(now);
    for (final car in s.cars) {
      if (!car.isAvailable || isOwned(car.carid)) continue;
      final d = Departure.of(car, elapsed);
      if (d == null) continue;
      final entry = PitBoardEntry(car, section, d, elapsed);
      final key = car.carid.isEmpty ? '${section.name}:${car.name}' : car.carid;
      final existing = byId[key];
      if (existing == null || entry.urgency < existing.urgency) byId[key] = entry;
    }
  }
  final ranked = byId.values.toList()
    ..sort((a, b) {
      var c = a.urgency.compareTo(b.urgency);
      if (c != 0) return c;
      c = a.departure.max.compareTo(b.departure.max);
      if (c != 0) return c;
      c = b.car.credits.compareTo(a.car.credits);
      if (c != 0) return c;
      return a.car.name.toLowerCase().compareTo(b.car.name.toLowerCase());
    });
  final leaving = ranked.where((e) => e.urgency <= 2).toList();
  return PitBoardData(List.unmodifiable(ranked), List.unmodifiable(leaving));
}

class PitBoardScreen extends StatefulWidget {
  const PitBoardScreen({super.key});

  @override
  State<PitBoardScreen> createState() => _PitBoardScreenState();
}

class _PitBoardScreenState extends State<PitBoardScreen> {
  PitBoardData? _cached;
  Object? _cacheKey;

  PitBoardData _board(GtData data, AppProvider provider, DateTime now) {
    final key = (data, provider.collectionRevision, DateUtils.dateOnly(now));
    if (_cached != null && key == _cacheKey) return _cached!;
    _cacheKey = key;
    return _cached = computePitBoard(data, now, provider.isOwned);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();

    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final data = provider.gtData;
        final Widget body;
        if (data == null && provider.isLoadingData) {
          body = const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (data == null) {
          body = SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: MessageState(
                icon: Icons.cloud_off_rounded,
                iconColor: Hud.red,
                title: l10n.dealerLoadError,
                body: l10n.pullToRetry,
              ),
            ),
          );
        } else {
          body = _BoardSlivers(board: _board(data, provider, now));
        }

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: Hud.accent,
              backgroundColor: Hud.surface,
              onRefresh: provider.refreshDealerData,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(Hud.gutter, 10, 8, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${l10n.navPitBoard} · ${DateFormat.MMMd(l10n.localeName).format(now)}'
                                  .toUpperCase(),
                              style: Hud.label(),
                            ),
                          ),
                          SettingsButton(onPressed: () => openSettings(context)),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Hud.gutter),
                      child: Semantics(
                        header: true,
                        child: Text(l10n.pitBoardTitle, style: Hud.heading(28)),
                      ),
                    ),
                  ),
                  body,
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BoardSlivers extends StatelessWidget {
  final PitBoardData board;
  const _BoardSlivers({required this.board});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hero = board.hero;
    if (hero == null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: MessageState(
            icon: Icons.verified_outlined,
            iconColor: Hud.accent,
            title: l10n.pitBoardAllCaughtUp,
            body: l10n.pitBoardAllCaughtUpBody,
          ),
        ),
      );
    }

    final total = formatCredits(l10n.localeName, board.leavingTotal);
    final rows = board.rows;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Hud.gutter, 14, Hud.gutter, 14),
            child: _HeroCard(entry: hero),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Hud.gutter, 0, Hud.gutter, 6),
            child: board.leaving.isNotEmpty
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.pitBoardLeavingSoon(board.leaving.length).toUpperCase(),
                          style: Hud.label(),
                        ),
                      ),
                      Semantics(
                        label: l10n.pitBoardTotalSemantics(total),
                        excludeSemantics: true,
                        child: Text(
                          l10n.pitBoardTotal(total),
                          key: const ValueKey('pitBoardTotal'),
                          style: Hud.mono(12, color: Hud.muted),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle_outline_rounded, size: 16, color: Hud.muted),
                          const SizedBox(width: 8),
                          Expanded(child: Text(l10n.pitBoardNothingSoon, style: Hud.sub.copyWith(fontSize: 13))),
                        ],
                      ),
                      if (rows.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(l10n.pitBoardNextDepartures.toUpperCase(), style: Hud.label()),
                      ],
                    ],
                  ),
          ),
        ),
        SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (context, i) {
            final e = rows[i];
            return DealerCarRow(
              key: ValueKey('pit-${e.car.carid}'),
              car: e.car,
              owned: false,
              departure: e.departure,
              showUrgencyBar: true,
              onTap: () => openCarDetail(
                context,
                car: e.car,
                section: e.section,
                daysElapsed: e.daysElapsed,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  final PitBoardEntry entry;
  const _HeroCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final car = entry.car;
    final section = entry.section == DealerSection.used ? l10n.sectionUsed : l10n.sectionLegend;
    return Pressable(
      onTap: () => openCarDetail(
        context,
        car: car,
        section: entry.section,
        daysElapsed: entry.daysElapsed,
      ),
      child: Container(
        key: const ValueKey('pitBoardHero'),
        decoration: BoxDecoration(
          color: const Color(0xFF0F1112),
          border: Border.all(color: Hud.border),
          borderRadius: BorderRadius.circular(Hud.radiusL),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 160,
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, 0.6),
                  radius: 0.85,
                  colors: [Color(0xFF1D2320), Color(0xFF0F1112)],
                  stops: [0, 0.7],
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    top: 18,
                    child: LayoutBuilder(
                      builder: (context, c) => Center(
                        child: CarImage(url: car.imageUrl, width: c.maxWidth * 0.8, height: c.maxHeight - 8),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: DaysChip(departure: entry.departure, background: Hud.background),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${car.manufacturer} · $section'.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Hud.sub,
                        ),
                        const SizedBox(height: 2),
                        Text(car.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: Hud.heading(18)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatCredits(l10n.localeName, car.credits),
                    style: Hud.mono(18, color: Hud.accent),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
