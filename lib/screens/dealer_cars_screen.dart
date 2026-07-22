import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/gt_data.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';
import '../widgets/car_card.dart';

/// Which dealer rotation a [DealerCarsScreen] shows.
enum DealerSection { used, legend }

/// Shared list screen for the Used Cars and Legend Cars tabs, which differ only
/// in title, accent color, and which GT-data section they read.
class DealerCarsScreen extends StatefulWidget {
  final String title;
  final Color accentColor;
  final DealerSection section;

  const DealerCarsScreen({
    super.key,
    required this.title,
    required this.accentColor,
    required this.section,
  });

  @override
  State<DealerCarsScreen> createState() => _DealerCarsScreenState();
}

class _DealerCarsScreenState extends State<DealerCarsScreen> {
  String _filter = 'all';

  List<CarEntry> _applyFilterSort(List<CarEntry> cars, AppProvider provider) {
    List<CarEntry> filtered;
    switch (_filter) {
      case 'available':
        filtered = cars.where((c) => c.state == 'normal').toList();
        break;
      case 'limited':
        filtered = cars.where((c) => c.isLimited).toList();
        break;
      case 'owned':
        filtered = cars.where((c) => provider.isOwned(c.carid)).toList();
        break;
      case 'soldout':
        filtered = cars.where((c) => c.isSoldOut).toList();
        break;
      default:
        filtered = List.of(cars);
    }
    filtered.sort((a, b) => a.estimateDays.compareTo(b.estimateDays));
    return filtered;
  }

  String _formatDate(String timestamp) {
    if (timestamp.isEmpty) return '—';
    try {
      // Handle YY-MM-DD format (e.g. "26-06-29")
      String normalized = timestamp;
      if (RegExp(r'^\d{2}-\d{2}-\d{2}$').hasMatch(timestamp)) {
        normalized = '20$timestamp';
      }
      final dt = DateTime.parse(normalized);
      final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
    } catch (_) {
      return timestamp;
    }
  }

  CarSection? _sectionOf(GtData? data) {
    if (data == null) return null;
    return widget.section == DealerSection.used ? data.used : data.legend;
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor;
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final isLoading = provider.isLoadingData;
        final error = provider.dataError;

        final section = _sectionOf(provider.gtData);
        final cars = _applyFilterSort(section?.cars ?? [], provider);
        final timestamp = _formatDate(section?.date ?? '');

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: GlowText(
              widget.title,
              glowColor: accent,
              glowRadius: 10,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(52),
              child: _FilterRow(
                selected: _filter,
                accentColor: accent,
                onSelected: (v) => setState(() => _filter = v),
              ),
            ),
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.background, Color(0xFF0D0D1A)],
              ),
            ),
            child: isLoading
                ? Center(child: CircularProgressIndicator(color: accent))
                : error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            error,
                            style: const TextStyle(
                              color: AppColors.neonPink,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        color: accent,
                        onRefresh: provider.refreshDealerData,
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverToBoxAdapter(
                              child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 4),
                                child: Text(
                                  '${cars.length} cars • updated $timestamp',
                                  style: const TextStyle(
                                    color: Color(0xFF888899),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final car = cars[index];
                                    return Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 12),
                                      child: DealerCarCard(
                                        car: car,
                                        isOwned: provider.isOwned(car.carid),
                                        onToggleOwned: () =>
                                            provider.toggleOwned(car.carid),
                                      ),
                                    );
                                  },
                                  childCount: cars.length,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        );
      },
    );
  }
}

class _FilterRow extends StatelessWidget {
  final String selected;
  final Color accentColor;
  final ValueChanged<String> onSelected;

  const _FilterRow({
    required this.selected,
    required this.accentColor,
    required this.onSelected,
  });

  static const _filters = [
    ('all', 'All'),
    ('available', 'Available'),
    ('owned', 'Owned'),
    ('limited', 'Limited'),
    ('soldout', 'Sold Out'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        scrollDirection: Axis.horizontal,
        children: _filters.map((entry) {
          final (value, label) = entry;
          final isSelected = selected == value;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(value),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? accentColor.withValues(alpha: 0.2)
                      : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? accentColor.withValues(alpha: 0.8)
                        : Colors.white.withValues(alpha: 0.15),
                    width: 1,
                  ),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? accentColor : const Color(0xFF888899),
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
