import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/gt_data.dart';

/// Locale-aware grouping of a credit amount ("1,450,600" / "1 450 600").
String formatCredits(String localeName, int credits) =>
    NumberFormat.decimalPattern(localeName).format(credits);

/// Formats the feed's section date ("26-06-29") for [localeName], e.g.
/// "Jun 29, 2026" (or "Jun 29" when [short]). Unparseable dates are shown
/// raw, missing ones as a dash.
String formatFeedDate(String raw, String localeName, {bool short = false}) {
  if (raw.isEmpty) return '—';
  final dt = CarSection.parseFeedDate(raw);
  if (dt == null) return raw;
  return (short ? DateFormat.MMMd(localeName) : DateFormat.yMMMd(localeName)).format(dt);
}

/// Two-letter region shown instead of flag emoji ("JP", "DE"...).
String regionCode(AppLocalizations l10n, String region) {
  final r = region.trim();
  if (r.isEmpty || r == 'other') return l10n.regionOther;
  return r.toUpperCase();
}

/// Departure estimate of a dealer car, shifted by the days elapsed since the
/// feed's rotation date. Null for sold-out cars / sentinel estimates.
@immutable
class Departure {
  final int min;
  final int max;
  const Departure(this.min, this.max);

  static Departure? of(CarEntry car, int elapsed) {
    final min = car.daysLeft(elapsed);
    if (min == null) return null;
    final max = car.maxDaysLeft(elapsed) ?? min;
    return Departure(min, max < min ? min : max);
  }

  bool get isLastDay => max <= 0;
  bool get isRange => max > min;
}

/// Compact chip text: "LAST DAY", "2 D", "3–5 D" (localized), or null when
/// the car has no departure estimate.
String? daysChipLabel(AppLocalizations l10n, Departure? d) {
  if (d == null) return null;
  if (d.isLastDay) return l10n.lastDay;
  if (d.isRange) return l10n.daysShortRange(d.min, d.max);
  return l10n.daysShort(d.min);
}

/// Localized label of a reward medal requirement ("gold" ...), falling back
/// to the raw feed value.
String medalLabel(AppLocalizations l10n, String raw) => switch (raw) {
      'gold' => l10n.medalGold,
      'silver' => l10n.medalSilver,
      'bronze' => l10n.medalBronze,
      _ => raw,
    };

/// One-line description of where else a car can be obtained.
String rewardLabel(AppLocalizations l10n, RewardCar reward) {
  if (reward.type == 'menubook') return l10n.rewardMenuBook(reward.name);
  final req = reward.requirement;
  final base = reward.type == 'mission' ? l10n.rewardMission(reward.name) : reward.name;
  return req == null || req.isEmpty ? base : '$base · ${medalLabel(l10n, req)}';
}
