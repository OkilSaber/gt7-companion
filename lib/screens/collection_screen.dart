import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/app_provider.dart';
import '../models/gt_data.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen>
    with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  String _filterRegion = 'all';
  bool _showOwnedOnly = false;
  String _sortBy = 'name';
  late TextEditingController _searchController;
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);
    _shimmerAnimation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  List<CollectionCar> _filtered(AppProvider provider) {
    final raw = provider.collectionWithOwned.where((car) {
      if (_showOwnedOnly && !car.isOwned) return false;
      if (_filterRegion != 'all' && car.region != _filterRegion) return false;
      if (_searchQuery.isNotEmpty &&
          !car.name.toLowerCase().contains(_searchQuery.toLowerCase()) &&
          !car.manufacturer
              .toLowerCase()
              .contains(_searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    raw.sort((a, b) {
      if (a.isOwned != b.isOwned) return a.isOwned ? 1 : -1;
      switch (_sortBy) {
        case 'brand':
          return a.manufacturer.compareTo(b.manufacturer);
        case 'country':
          return a.region.compareTo(b.region);
        default:
          return a.name.compareTo(b.name);
      }
    });

    return raw;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final isLoading = provider.isLoadingCars;
        final filtered = isLoading ? <CollectionCar>[] : _filtered(provider);
        final owned = provider.ownedCount;
        final total = provider.totalCount;
        final percentage = total > 0 ? owned / total : 0.0;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.background, Color(0xFF0D0D1A)],
              ),
            ),
            child: CustomScrollView(
              slivers: [
                _buildAppBar(owned, total, percentage),
                SliverToBoxAdapter(
                  child: LinearProgressIndicator(
                    value: percentage,
                    backgroundColor: AppColors.glassBorder,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.neonGreen),
                    minHeight: 2,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: _buildSearchBar(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: _buildFilterRow(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: _buildSortRow(),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                if (isLoading)
                  _buildShimmerGrid()
                else if (filtered.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'No cars found',
                        style:
                            TextStyle(color: Color(0xFF888899), fontSize: 16),
                      ),
                    ),
                  )
                else
                  _buildGrid(filtered, provider),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppBar(int owned, int total, double percentage) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: AppColors.background.withValues(alpha: 0.92),
      expandedHeight: 0,
      leading: Padding(
        padding: const EdgeInsets.all(10),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: percentage,
                strokeWidth: 2.5,
                backgroundColor: AppColors.glassBorder,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.neonGreen),
              ),
              Text(
                '${(percentage * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.neonGreen,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
      title: Column(
        children: [
          const GlowText(
            'MY COLLECTION',
            glowColor: AppColors.neonGreen,
            glowRadius: 8,
            style: TextStyle(
              color: AppColors.neonGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),
          GlowText(
            '$owned / $total cars owned',
            glowColor: AppColors.neonGreen,
            glowRadius: 4,
            style: const TextStyle(
              color: AppColors.neonGreen,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.glassWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.glassBorder, width: 1),
        ),
        child: TextField(
          controller: _searchController,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search cars or manufacturers...',
            hintStyle: const TextStyle(color: Color(0xFF666680), fontSize: 14),
            prefixIcon: const Icon(Icons.search_rounded,
                color: Color(0xFF666680), size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: Color(0xFF666680), size: 18),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          ),
          onChanged: (v) => setState(() => _searchQuery = v),
        ),
      ),
    );
  }

  Widget _buildSortRow() {
    const sorts = [
      ('name', 'Name'),
      ('brand', 'Brand'),
      ('country', 'Country'),
    ];
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: sorts.map((s) {
          final selected = _sortBy == s.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _sortBy = s.$1),
              child: _FilterChip(
                label: s.$2,
                selected: selected,
                color: AppColors.neonPurple,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFilterRow() {
    const regions = [
      ('all', 'All'),
      ('jp', '🇯🇵 JP'),
      ('us', '🇺🇸 US'),
      ('de', '🇩🇪 DE'),
      ('fr', '🇫🇷 FR'),
      ('it', '🇮🇹 IT'),
      ('gb', '🇬🇧 GB'),
    ];

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          ...regions.map((r) {
            final selected = _filterRegion == r.$1;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _filterRegion = r.$1),
                child: _FilterChip(
                  label: r.$2,
                  selected: selected,
                  color: AppColors.neonGreen,
                ),
              ),
            );
          }),
          GestureDetector(
            onTap: () => setState(() => _showOwnedOnly = !_showOwnedOnly),
            child: _FilterChip(
              label: 'Owned Only',
              selected: _showOwnedOnly,
              color: AppColors.neonCyan,
            ),
          ),
        ],
      ),
    );
  }

  SliverGrid _buildShimmerGrid() {
    return SliverGrid(
      delegate: SliverChildBuilderDelegate(
        (context, _) => AnimatedBuilder(
          animation: _shimmerAnimation,
          builder: (_, __) => Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.glassWhite
                  .withValues(alpha: _shimmerAnimation.value),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        childCount: 12,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.70,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
    );
  }

  SliverGrid _buildGrid(List<CollectionCar> cars, AppProvider provider) {
    return SliverGrid(
      delegate: SliverChildBuilderDelegate(
        (context, i) => Padding(
          padding: const EdgeInsets.all(4),
          child: _CarCard(
            car: cars[i],
            onTap: () => provider.toggleOwned(cars[i].id),
          ),
        ),
        childCount: cars.length,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.70,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.18) : AppColors.glassWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: selected ? color : AppColors.glassBorder,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: selected
            ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 6)]
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? color : const Color(0xFFBBBBCC),
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _CarCard extends StatelessWidget {
  final CollectionCar car;
  final VoidCallback onTap;

  const _CarCard({required this.car, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final borderColor = car.isOwned
        ? AppColors.neonGreen.withValues(alpha: 0.7)
        : AppColors.glassBorder;

    return GestureDetector(
      onTap: onTap,
      child: _cardContent(borderColor),
    );
  }

  Widget _cardContent(Color borderColor) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.glassWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: car.isOwned ? 1.5 : 1),
        boxShadow: car.isOwned
            ? [
                BoxShadow(
                  color: AppColors.neonGreen.withValues(alpha: 0.15),
                  blurRadius: 12,
                  spreadRadius: 1,
                )
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: _buildImage()),
                Expanded(flex: 2, child: _buildInfo()),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: _buildOwnedToggle(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (car.imageUrl != null && car.imageUrl!.isNotEmpty) {
      return Container(
        color: const Color(0xFF0E0E1C),
        padding: const EdgeInsets.all(8),
        child: CachedNetworkImage(
          imageUrl: car.imageUrl!,
          fit: BoxFit.contain,
          placeholder: (_, __) => _imagePlaceholder(),
          errorWidget: (_, __, ___) => _imagePlaceholder(),
        ),
      );
    }
    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.glassWhite,
      child: const Center(
        child: Icon(Icons.directions_car_rounded,
            color: Color(0xFF444460), size: 40),
      ),
    );
  }

  Widget _buildInfo() {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      color: AppColors.surface.withValues(alpha: 0.85),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              car.name,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            car.manufacturer,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF888899), fontSize: 10),
          ),
          const SizedBox(height: 4),
          Text(
            AppColors.regionFlag(car.region),
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildOwnedToggle() {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: car.isOwned
            ? AppColors.neonGreen.withValues(alpha: 0.2)
            : AppColors.background.withValues(alpha: 0.7),
        border: Border.all(
          color: car.isOwned ? AppColors.neonGreen : const Color(0xFF555575),
          width: 1.5,
        ),
        boxShadow: car.isOwned
            ? [
                BoxShadow(
                  color: AppColors.neonGreen.withValues(alpha: 0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ]
            : null,
      ),
      child: car.isOwned
          ? const Icon(Icons.check_rounded,
              color: AppColors.neonGreen, size: 16)
          : null,
    );
  }
}
