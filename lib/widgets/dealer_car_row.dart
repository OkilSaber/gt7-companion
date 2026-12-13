import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/gt_data.dart';
import '../theme/hud_theme.dart';
import '../utils/format.dart';
import 'hud_widgets.dart';

/// Compact dealer row: thumbnail, name + subtitle (or urgency bar), price and
/// days chip. Sold-out cars are dimmed.
class DealerCarRow extends StatelessWidget {
  final CarEntry car;
  final bool owned;
  final Departure? departure;
  final VoidCallback? onTap;

  /// Pit board style: show the 3-segment urgency bar instead of the
  /// "region · state" subtitle.
  final bool showUrgencyBar;

  const DealerCarRow({
    super.key,
    required this.car,
    required this.owned,
    required this.departure,
    this.onTap,
    this.showUrgencyBar = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = departure;
    final row = Container(
      constraints: const BoxConstraints(minHeight: 74),
      padding: const EdgeInsets.symmetric(horizontal: Hud.gutter, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1A1D1F))),
      ),
      child: Row(
        children: [
          CarThumb(url: car.imageUrl, owned: owned),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  car.fullName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Hud.body,
                ),
                if (showUrgencyBar && d != null) ...[
                  const SizedBox(height: 7),
                  UrgencyBar(daysLeft: d.isLastDay ? 0 : d.min),
                ] else ...[
                  const SizedBox(height: 2),
                  _Subtitle(car: car, owned: owned, l10n: l10n),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(formatCredits(l10n.localeName, car.credits), style: Hud.mono(13)),
              const SizedBox(height: 5),
              DaysChip(departure: d, soldOut: car.isSoldOut),
            ],
          ),
        ],
      ),
    );
    return Opacity(
      opacity: car.isSoldOut ? 0.4 : 1,
      child: Pressable(onTap: onTap, child: row),
    );
  }
}

class _Subtitle extends StatelessWidget {
  final CarEntry car;
  final bool owned;
  final AppLocalizations l10n;

  const _Subtitle({required this.car, required this.owned, required this.l10n});

  @override
  Widget build(BuildContext context) {
    if (owned) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, size: 13, color: Hud.accent),
          const SizedBox(width: 3),
          Text(l10n.owned, style: Hud.sub.copyWith(color: Hud.accent)),
        ],
      );
    }
    final region = regionCode(l10n, car.region);
    final String? state = car.isSoldOut
        ? l10n.stateSoldOut
        : car.isLimited
            ? l10n.stateLimited
            : null;
    return Text.rich(
      TextSpan(
        text: region,
        children: [
          if (state != null) TextSpan(text: ' · $state'),
          if (car.isNew && !car.isSoldOut)
            TextSpan(
              text: ' · ${l10n.stateNew}',
              style: const TextStyle(color: Hud.accent),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Hud.sub,
    );
  }
}
