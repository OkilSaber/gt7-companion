import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../models/gt_data.dart';
import '../providers/app_provider.dart';
import '../theme/hud_theme.dart';
import '../utils/format.dart';
import '../widgets/hud_widgets.dart';
import 'about_screen.dart';

/// Regions with their own filter chip / progress bar; everything else is
/// grouped under "other".
const knownRegions = ['jp', 'us', 'de', 'gb', 'fr', 'it'];

String regionBucket(String region) => knownRegions.contains(region) ? region : 'other';

/// Owned / total for one region bucket.
@immutable
class RegionProgress {
  final String region;
  final int owned;
  final int total;
  const RegionProgress(this.region, this.owned, this.total);
  double get ratio => total == 0 ? 0 : owned / total;
}

/// Per-region completion, biggest regions first, "other" last.
@visibleForTesting
List<RegionProgress> regionProgress(List<CollectionCar> cars) {
  final owned = <String, int>{};
  final total = <String, int>{};
  for (final c in cars) {
    final r = regionBucket(c.region);
    total[r] = (total[r] ?? 0) + 1;
    if (c.isOwned) owned[r] = (owned[r] ?? 0) + 1;
  }
  final list = [
    for (final r in total.keys) RegionProgress(r, owned[r] ?? 0, total[r]!),
  ]..sort((a, b) {
      if ((a.region == 'other') != (b.region == 'other')) return a.region == 'other' ? 1 : -1;
      final c = b.total.compareTo(a.total);
      return c != 0 ? c : a.region.compareTo(b.region);
    });
  return list;
}

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  String _searchQuery = '';
  String _filterRegion = 'all';
  bool _showOwnedOnly = false;
  // Brand first: model names alone ("1 '26", "1200 '66") sort meaninglessly.
  String _sortBy = 'brand';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Memoized results: filtering + sorting the full catalog is only redone
  // when the collection/ownership or a filter actually changed, not on every
  // provider notification (e.g. dealer-data loads on other tabs).
  List<CollectionCar>? _cachedFiltered;
  Object? _cacheKey;
  List<RegionProgress>? _cachedRegions;
  int? _regionsRevision;

  List<CollectionCar> _filtered(AppProvider provider) {
    final key = (
      provider.collectionRevision,
      _searchQuery,
      _filterRegion,
      _showOwnedOnly,
      _sortBy,
    );
    if (_cachedFiltered != null && key == _cacheKey) return _cachedFiltered!;
    _cacheKey = key;
    return _cachedFiltered = filterAndSortCollection(
      provider.collectionWithOwned,
      query: _searchQuery,
      region: _filterRegion,
      ownedOnly: _showOwnedOnly,
      sortBy: _sortBy,
    );
  }

  List<RegionProgress> _regions(AppProvider provider) {
    if (_cachedRegions != null && _regionsRevision == provider.collectionRevision) {
      return _cachedRegions!;
    }
    _regionsRevision = provider.collectionRevision;
    return _cachedRegions = regionProgress(provider.collectionWithOwned);
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _filterRegion = 'all';
      _showOwnedOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final total = provider.totalCount;
        final hasCars = total > 0;
        final loadingFirst = provider.isLoadingCars && !hasCars;
        final regions = hasCars ? _regions(provider) : const <RegionProgress>[];
        final cars = hasCars ? _filtered(provider) : const <CollectionCar>[];

        final List<Widget> content;
        if (loadingFirst) {
          content = const [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            ),
          ];
        } else if (!hasCars) {
          content = [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: MessageState(
                  icon: Icons.cloud_off_rounded,
                  iconColor: Hud.red,
                  title: l10n.carListLoadError,
                  body: l10n.pullToRetry,
                ),
              ),
            ),
          ];
        } else {
          content = [
            SliverToBoxAdapter(
              child: _Summary(owned: provider.ownedCount, total: total, regions: regions),
            ),
            SliverToBoxAdapter(child: _buildSearch(l10n)),
            SliverToBoxAdapter(child: _buildFilters(l10n, regions)),
            const SliverToBoxAdapter(child: Divider()),
            if (cars.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: MessageState(
                    icon: Icons.search_off_rounded,
                    title: l10n.noCarsMatch,
                    action: TextButton(onPressed: _clearFilters, child: Text(l10n.clearFilters)),
                  ),
                ),
              )
            else
              SliverList.builder(
                itemCount: cars.length,
                itemBuilder: (context, i) {
                  final car = cars[i];
                  return _GarageRow(
                    key: ValueKey(car.id),
                    car: car,
                    onToggle: () => provider.toggleOwned(car.id),
                  );
                },
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ];
        }

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: Hud.accent,
              backgroundColor: Hud.surface,
              onRefresh: provider.refreshAll,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(Hud.gutter, 12, 8, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(l10n.garageTitle, style: Hud.heading(28)),
                            ),
                          ),
                          SettingsButton(onPressed: () => openSettings(context)),
                        ],
                      ),
                    ),
                  ),
                  ...content,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearch(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Hud.gutter, 18, Hud.gutter, 4),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              textInputAction: TextInputAction.search,
              style: Hud.body,
              decoration: InputDecoration(
                labelText: l10n.searchLabel,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clearSearch,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            tooltip: l10n.sortBy,
            initialValue: _sortBy,
            onSelected: (v) => setState(() => _sortBy = v),
            icon: const Icon(Icons.sort_rounded, color: Hud.muted),
            itemBuilder: (_) => [
              for (final (value, label) in [
                ('name', l10n.sortName),
                ('brand', l10n.sortBrand),
                ('country', l10n.sortCountry),
              ])
                CheckedPopupMenuItem(
                  value: value,
                  checked: _sortBy == value,
                  child: Text(label),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(AppLocalizations l10n, List<RegionProgress> regions) {
    return FilterBar(
      chips: [
        HudFilterChip(
          label: l10n.ownedOnly,
          selected: _showOwnedOnly,
          onTap: () => setState(() => _showOwnedOnly = !_showOwnedOnly),
        ),
        HudFilterChip(
          label: l10n.regionAll,
          selected: _filterRegion == 'all',
          onTap: () => setState(() => _filterRegion = 'all'),
        ),
        for (final r in regions)
          HudFilterChip(
            label: regionCode(l10n, r.region),
            selected: _filterRegion == r.region,
            onTap: () => setState(() => _filterRegion = r.region),
          ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  final int owned;
  final int total;
  final List<RegionProgress> regions;

  const _Summary({required this.owned, required this.total, required this.regions});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ratio = total == 0 ? 0.0 : owned / total;
    final percent = (ratio * 100).floor();
    String fmt(int v) => formatCredits(l10n.localeName, v);

    return Padding(
      padding: const EdgeInsets.fromLTRB(Hud.gutter, 16, Hud.gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Semantics(
                label: l10n.ownedOfTotalSemantics(owned, total, percent),
                excludeSemantics: true,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: ratio),
                  duration: Hud.motion(context, 250),
                  curve: Curves.easeOut,
                  builder: (_, v, child) => ArcGauge(
                    value: v,
                    color: Hud.accent,
                    size: 112,
                    strokeWidth: 8,
                    child: child,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$percent%', style: Hud.mono(24, weight: FontWeight.w700)),
                        Text(l10n.completion.toUpperCase(), style: Hud.label(size: 9)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.ownedLabel.toUpperCase(), style: Hud.label()),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text.rich(
                          TextSpan(
                            text: fmt(owned),
                            children: [
                              TextSpan(
                                text: ' / ${fmt(total)}',
                                style: Hud.mono(17, color: Hud.muted),
                              ),
                            ],
                          ),
                          style: Hud.mono(32, weight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(l10n.remainingCars(total - owned), style: Hud.sub.copyWith(fontSize: 12.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (regions.length > 1) ...[
            const SizedBox(height: 20),
            Text(l10n.byRegion.toUpperCase(), style: Hud.label()),
            const SizedBox(height: 8),
            for (final r in regions)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: Text(
                        regionCode(l10n, r.region),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Hud.label(color: Hud.textSecondary, size: 11.5),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: r.ratio,
                          minHeight: 4,
                          color: Hud.accent,
                          backgroundColor: Hud.track,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 72,
                      child: Text(
                        '${fmt(r.owned)}/${fmt(r.total)}',
                        textAlign: TextAlign.end,
                        style: Hud.mono(12, color: Hud.muted),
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

class _GarageRow extends StatelessWidget {
  final CollectionCar car;
  final VoidCallback onToggle;

  const _GarageRow({super.key, required this.car, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final owned = car.isOwned;
    return Semantics(
      toggled: owned,
      label: owned ? l10n.unmarkOwnedTooltip(car.name) : l10n.markOwnedTooltip(car.name),
      excludeSemantics: true,
      child: Pressable(
        onTap: onToggle,
        child: Container(
          padding: const EdgeInsets.fromLTRB(Hud.gutter, 10, 12, 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFF1A1D1F))),
          ),
          child: Row(
            children: [
              CarThumb(url: car.imageUrl ?? gtCarImageUrl(car.id), owned: owned),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(car.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: Hud.body),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (car.manufacturer.isNotEmpty) car.manufacturer,
                        regionCode(l10n, car.region),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: owned ? Hud.sub.copyWith(color: Hud.accent) : Hud.sub,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 48,
                height: 48,
                child: AnimatedSwitcher(
                  duration: Hud.motion(context, 150),
                  child: Icon(
                    owned ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                    key: ValueKey(owned),
                    color: owned ? Hud.accent : Hud.muted,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filters the collection and sorts it by the chosen key, with name/id
/// tie-breakers so the order is deterministic
/// (List.sort is not stable, so equal brands/regions used to shuffle).
/// [region] "other" matches every region outside [knownRegions].
@visibleForTesting
List<CollectionCar> filterAndSortCollection(
  List<CollectionCar> cars, {
  String query = '',
  String region = 'all',
  bool ownedOnly = false,
  String sortBy = 'name',
}) {
  // Every word must appear in "brand model" (accents and case ignored), so
  // "nissan skyline" or "citroen" match.
  final terms = foldForSearch(query).split(' ').where((t) => t.isNotEmpty).toList();
  final result = cars.where((car) {
    if (ownedOnly && !car.isOwned) return false;
    if (region != 'all' && regionBucket(car.region) != region) return false;
    if (terms.isNotEmpty) {
      final haystack = foldForSearch('${car.manufacturer} ${car.name}');
      if (!terms.every(haystack.contains)) return false;
    }
    return true;
  }).toList();

  int byName(CollectionCar a, CollectionCar b) {
    final c = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return c != 0 ? c : a.id.compareTo(b.id);
  }

  // Ownership is deliberately not a sort key: toggling a car would make it
  // jump away from under the user's finger.
  result.sort((a, b) {
    final int primary;
    switch (sortBy) {
      case 'brand':
        primary = a.manufacturer.toLowerCase().compareTo(b.manufacturer.toLowerCase());
      case 'country':
        primary = a.region.compareTo(b.region);
      default:
        primary = 0;
    }
    return primary != 0 ? primary : byName(a, b);
  });
  return result;
}

const _accents = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a',
  'ç': 'c', 'č': 'c',
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ě': 'e',
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
  'ñ': 'n', 'ň': 'n',
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ø': 'o',
  'ř': 'r', 'š': 's', 'ß': 'ss',
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ů': 'u',
  'ý': 'y', 'ÿ': 'y', 'ž': 'z',
};

/// Lower-cases, strips common Latin accents and collapses punctuation and
/// whitespace to single spaces, for forgiving search matching.
@visibleForTesting
String foldForSearch(String input) {
  final b = StringBuffer();
  for (final ch in input.toLowerCase().split('')) {
    b.write(_accents[ch] ?? ch);
  }
  return b
      .toString()
      .replaceAll(RegExp(r"[^a-z0-9'\u3040-\u30ff\u4e00-\u9fff]+"), ' ')
      .trim();
}
