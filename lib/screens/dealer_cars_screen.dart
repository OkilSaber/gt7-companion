import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/gt_data.dart';
import '../providers/app_provider.dart';
import '../theme/hud_theme.dart';
import '../utils/format.dart';
import '../widgets/dealer_car_row.dart';
import '../widgets/hud_widgets.dart';
import 'car_detail_screen.dart';

/// Which dealer rotation a [DealerCarsScreen] shows.
enum DealerSection { used, legend }

extension DealerSectionData on DealerSection {
  CarSection? of(GtData? data) => data == null
      ? null
      : this == DealerSection.used
          ? data.used
          : data.legend;
}

/// Shared list screen for the Used and Legend tabs, which differ only in
/// title and which GT-data section they read.
class DealerCarsScreen extends StatefulWidget {
  final DealerSection section;

  const DealerCarsScreen({super.key, required this.section});

  @override
  State<DealerCarsScreen> createState() => _DealerCarsScreenState();
}

class _DealerCarsScreenState extends State<DealerCarsScreen> {
  String _filter = 'all';

  // Memoized filter/sort result: the provider notifies for unrelated changes
  // (collection loads, toggles on other tabs), and all tabs stay mounted in
  // the IndexedStack, so don't redo the work unless an input changed.
  List<CarEntry>? _cachedCars;
  Object? _cacheKey;

  List<CarEntry> _visibleCars(CarSection? section, AppProvider provider) {
    final cars = section?.cars ?? const <CarEntry>[];
    // The ownership filters also depend on ownership.
    final dependsOnOwnership = _filter == 'owned' || _filter == 'notowned';
    final key = (
      cars,
      _filter,
      dependsOnOwnership ? provider.collectionRevision : 0,
    );
    if (_cachedCars != null && key == _cacheKey) return _cachedCars!;
    _cacheKey = key;
    return _cachedCars = applyDealerFilterSort(cars, _filter, provider.isOwned);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = widget.section == DealerSection.used ? l10n.usedTitle : l10n.legendTitle;

    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final section = widget.section.of(provider.gtData);
        final hasData = section != null;
        final cars = _visibleCars(section, provider);
        final elapsed = section?.daysSinceUpdate(DateTime.now()) ?? 0;

        // Full-screen spinner / error only when there is nothing to show yet.
        // Otherwise keep the list mounted: replacing it with a spinner while
        // pull-to-refresh runs tore down the RefreshIndicator mid-gesture and
        // lost the scroll position.
        final Widget body;
        if (!hasData && provider.isLoadingData) {
          body = const Center(child: CircularProgressIndicator());
        } else {
          body = RefreshIndicator(
            color: Hud.accent,
            backgroundColor: Hud.surface,
            onRefresh: provider.refreshDealerData,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (!hasData)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: MessageState(
                        icon: Icons.cloud_off_rounded,
                        iconColor: Hud.red,
                        title: l10n.dealerLoadError,
                        body: l10n.pullToRetry,
                      ),
                    ),
                  )
                else if (cars.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: MessageState(
                        icon: Icons.filter_alt_off_outlined,
                        title: l10n.noCarsMatch,
                        action: TextButton(
                          onPressed: () => setState(() => _filter = 'all'),
                          child: Text(l10n.clearFilters),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.only(bottom: 24),
                    sliver: SliverList.builder(
                      itemCount: cars.length,
                      itemBuilder: (context, index) {
                        final car = cars[index];
                        return DealerCarRow(
                          key: ValueKey(car.carid),
                          car: car,
                          owned: provider.isOwned(car.carid),
                          departure: Departure.of(car, elapsed),
                          onTap: () => openCarDetail(
                            context,
                            car: car,
                            section: widget.section,
                            daysElapsed: elapsed,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Hud.gutter, 18, Hud.gutter, 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(title, style: Hud.heading(28)),
                        ),
                      ),
                      if (hasData)
                        Text(
                          [
                            l10n.updatedOn(formatFeedDate(section.date, l10n.localeName, short: true)),
                            if (provider.dataError != null) l10n.offline,
                          ].join(' · ').toUpperCase(),
                          style: Hud.mono(11.5, color: Hud.muted),
                        ),
                    ],
                  ),
                ),
                if (hasData)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Hud.gutter),
                    child: Text(
                      l10n.carsCount(cars.length).toUpperCase(),
                      style: Hud.label(size: 11),
                    ),
                  ),
                const SizedBox(height: 6),
                FilterBar(
                  chips: [
                    for (final (value, label) in [
                      ('all', l10n.filterAll),
                      ('notowned', l10n.filterNotOwned),
                      ('new', l10n.filterNew),
                      ('available', l10n.filterAvailable),
                      ('limited', l10n.filterLimited),
                      ('owned', l10n.filterOwned),
                      ('soldout', l10n.filterSoldOut),
                    ])
                      HudFilterChip(
                        label: label,
                        selected: _filter == value,
                        onTap: () => setState(() => _filter = value),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                const Divider(),
                Expanded(child: body),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Filters [cars] by [filter] and sorts them: cars leaving soonest first,
/// sold-out cars last (the feed gives them negative sentinel estimates, which
/// previously floated them to the top), ties broken by name so the order is
/// stable across rebuilds (List.sort is not stable).
@visibleForTesting
List<CarEntry> applyDealerFilterSort(
  List<CarEntry> cars,
  String filter,
  bool Function(String carid) isOwned,
) {
  final Iterable<CarEntry> filtered = switch (filter) {
    // Limited-stock cars can still be bought, so they count as available.
    'available' => cars.where((c) => c.isAvailable),
    'new' => cars.where((c) => c.isNew),
    'limited' => cars.where((c) => c.isLimited),
    'owned' => cars.where((c) => isOwned(c.carid)),
    'notowned' => cars.where((c) => !isOwned(c.carid)),
    'soldout' => cars.where((c) => c.isSoldOut),
    _ => cars,
  };
  final result = filtered.toList();
  result.sort((a, b) {
    if (a.isAvailable != b.isAvailable) return a.isAvailable ? -1 : 1;
    // Negative estimates are "unknown" sentinels (the feed sends -2 for cars
    // it has no history for): list them after every car with a real estimate
    // instead of ahead of the ones leaving tomorrow.
    int days(CarEntry c) => c.estimateDays < 0 ? 1 << 30 : c.estimateDays;
    final byDays = days(a).compareTo(days(b));
    if (byDays != 0) return byDays;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return result;
}
