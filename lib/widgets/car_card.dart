import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/gt_data.dart';
import '../theme/app_theme.dart';
import 'glass_container.dart';

class DealerCarCard extends StatelessWidget {
  final CarEntry car;
  final bool isOwned;
  final VoidCallback? onToggleOwned;

  const DealerCarCard({
    super.key,
    required this.car,
    this.isOwned = false,
    this.onToggleOwned,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = car.isSoldOut
        ? AppColors.stateSoldOut
        : car.isLimited
            ? AppColors.stateLimited
            : AppColors.stateNormal;

    return GlassCard(
      padding: EdgeInsets.zero,
      borderColor: accentColor.withValues(alpha:0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Car image header
          _CarImageHeader(
            car: car,
            accentColor: accentColor,
            isOwned: isOwned,
            onToggleOwned: onToggleOwned,
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + flag
                Row(
                  children: [
                    RegionFlag(region: car.region),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        car.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  car.manufacturer,
                  style: const TextStyle(
                    color: Color(0xFF8888AA),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),

                // Price
                Row(
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        size: 14, color: AppColors.neonYellow),
                    const SizedBox(width: 4),
                    GlowText(
                      '${_formatCredits(car.credits)} Cr.',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.neonYellow,
                      ),
                      glowColor: AppColors.neonYellow,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // State badge + days
                Row(
                  children: [
                    StateBadge(state: car.state, isNew: car.isNew),
                    const Spacer(),
                    if (car.estimateDays > 0) ...[
                      const Icon(Icons.schedule_rounded,
                          size: 12, color: Color(0xFF888899)),
                      const SizedBox(width: 3),
                      Text(
                        '${car.estimateDays}d',
                        style: const TextStyle(
                          color: Color(0xFF888899),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),

                // Extras
                if (car.lotteryCar != null) ...[
                  const SizedBox(height: 6),
                  NeonBadge(
                    label: 'LOTTERY ${car.lotteryCar}',
                    color: AppColors.neonPurple,
                    icon: Icons.casino_rounded,
                  ),
                ],
                if (car.rewardCar != null) ...[
                  const SizedBox(height: 6),
                  _RewardInfo(reward: car.rewardCar!),
                ],
                if (car.engineSwap != null) ...[
                  const SizedBox(height: 6),
                  _EngineSwapInfo(swap: car.engineSwap!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatCredits(int c) {
    if (c >= 1000000) return '${(c / 1000000).toStringAsFixed(1)}M';
    if (c >= 1000) return '${(c / 1000).toStringAsFixed(0)}K';
    return c.toString();
  }
}

class _CarImageHeader extends StatelessWidget {
  final CarEntry car;
  final Color accentColor;
  final bool isOwned;
  final VoidCallback? onToggleOwned;

  const _CarImageHeader({
    required this.car,
    required this.accentColor,
    this.isOwned = false,
    this.onToggleOwned,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accentColor.withValues(alpha:0.15),
            AppColors.glassWhite,
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Stack(
          children: [
            Center(
              child: CachedNetworkImage(
                imageUrl: _gtCarImageUrl(car.carid),
                height: 100,
                fit: BoxFit.contain,
                placeholder: (_, __) => _CarPlaceholder(car: car),
                errorWidget: (_, __, ___) => _CarPlaceholder(car: car),
              ),
            ),
            if (car.isSoldOut)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha:0.5),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: const Center(
                    child: Text(
                      'SOLD OUT',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                ),
              ),
            if (onToggleOwned != null)
              Positioned(
                top: 8,
                right: 8,
                child: _OwnedToggle(
                  isOwned: isOwned,
                  onTap: onToggleOwned!,
                ),
              )
            else if (isOwned)
              const Positioned(
                top: 8,
                right: 8,
                child: _OwnedToggle(isOwned: true),
              ),
          ],
        ),
      ),
    );
  }

  String _gtCarImageUrl(String carid) {
    final id = carid.startsWith('car') ? carid : 'car$carid';
    return 'https://www.gran-turismo.com/common/dist/gt7/carlist/car_thumbnails/$id.png';
  }
}

class _OwnedToggle extends StatelessWidget {
  final bool isOwned;
  final VoidCallback? onTap;

  const _OwnedToggle({required this.isOwned, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = isOwned ? AppColors.neonGreen : const Color(0xFF888899);
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isOwned
            ? AppColors.neonGreen.withValues(alpha: 0.2)
            : Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: isOwned ? 0.7 : 0.5),
          width: 1,
        ),
        boxShadow: isOwned
            ? [
                BoxShadow(
                  color: AppColors.neonGreen.withValues(alpha: 0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOwned ? Icons.check_circle_rounded : Icons.add_rounded,
            color: color,
            size: 12,
          ),
          const SizedBox(width: 3),
          Text(
            isOwned ? 'OWNED' : 'OWN',
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return pill;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: pill,
    );
  }
}

class _CarPlaceholder extends StatelessWidget {
  final CarEntry car;
  const _CarPlaceholder({required this.car});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppColors.regionFlag(car.region),
            style: const TextStyle(fontSize: 30),
          ),
          const SizedBox(height: 4),
          const Icon(Icons.directions_car_rounded,
              color: Colors.white24, size: 32),
        ],
      ),
    );
  }
}

class _RewardInfo extends StatelessWidget {
  final RewardCar reward;
  const _RewardInfo({required this.reward});

  @override
  Widget build(BuildContext context) {
    final isMenu = reward.type == 'menubook';
    return Row(
      children: [
        Icon(
          isMenu ? Icons.menu_book_rounded : Icons.emoji_events_rounded,
          size: 11,
          color: AppColors.neonCyan,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            isMenu
                ? 'Menu Book ${reward.name}'
                : '${reward.name}${reward.requirement != null ? " (${reward.requirement})" : ""}',
            style: const TextStyle(
              color: AppColors.neonCyan,
              fontSize: 10,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _EngineSwapInfo extends StatelessWidget {
  final EngineSwap swap;
  const _EngineSwapInfo({required this.swap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.settings_rounded, size: 11, color: Color(0xFF888899)),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            '🔧 ${swap.engineName}',
            style: const TextStyle(
              color: Color(0xFF7777AA),
              fontSize: 10,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
