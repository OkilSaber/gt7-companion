import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/hud_theme.dart';
import '../utils/format.dart';

/// Car thumbnail from the official GT7 car list (transparent PNG), decoded at
/// display size. Falls back to a neutral car glyph while loading / on error.
class CarImage extends StatelessWidget {
  final String? url;
  final double width;
  final double height;

  const CarImage({super.key, required this.url, required this.width, required this.height});

  /// Widget tests have no network or path_provider: render the placeholder.
  @visibleForTesting
  static bool debugDisableNetwork = false;

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      Icons.directions_car_filled_outlined,
      color: Hud.borderStrong,
      size: math.min(height * 0.6, 48),
    );
    final u = url;
    if (u == null || u.isEmpty || debugDisableNetwork) {
      return SizedBox(width: width, height: height, child: Center(child: placeholder));
    }
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return CachedNetworkImage(
      imageUrl: u,
      width: width,
      height: height,
      fit: BoxFit.contain,
      memCacheWidth: (width * dpr).round(),
      fadeInDuration: Hud.motion(context, 200),
      placeholder: (_, __) => Center(child: placeholder),
      errorWidget: (_, __, ___) => Center(child: placeholder),
    );
  }
}

/// 96x54 rounded dark box holding a car thumbnail; lime border when owned.
class CarThumb extends StatelessWidget {
  final String? url;
  final bool owned;
  final double width;
  final double height;

  const CarThumb({
    super.key,
    required this.url,
    this.owned = false,
    this.width = 96,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Hud.surface,
        borderRadius: BorderRadius.circular(Hud.radiusS),
        border: Border.all(color: owned ? Hud.accentBorder : Hud.border),
      ),
      clipBehavior: Clip.antiAlias,
      // The PNGs have generous transparent margins: overscan slightly so the
      // car fills the box like in the mockup.
      child: Transform.scale(
        scale: 1.12,
        child: CarImage(url: url, width: width, height: height),
      ),
    );
  }
}

/// Small outlined caps chip ("2 D", "LAST DAY", "SOLD").
class HudChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color borderColor;
  final Color? background;

  const HudChip({
    super.key,
    required this.label,
    this.color = Hud.muted,
    this.borderColor = Hud.borderStrong,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        style: Hud.label(color: color, size: 11).copyWith(letterSpacing: 0.66),
      ),
    );
  }
}

/// Days-left chip colored by urgency; "SOLD" for sold-out cars.
class DaysChip extends StatelessWidget {
  final Departure? departure;
  final bool soldOut;
  final Color? background;

  const DaysChip({super.key, required this.departure, this.soldOut = false, this.background});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (soldOut) return HudChip(label: l10n.soldOutChip);
    final label = daysChipLabel(l10n, departure);
    if (label == null) return const SizedBox.shrink();
    final days = departure!.isLastDay ? 0 : departure!.min;
    return Semantics(
      label: l10n.daysLeft(days),
      excludeSemantics: true,
      child: HudChip(
        label: label,
        color: Hud.urgencyColor(days),
        borderColor: Hud.urgencyBorder(days),
        background: background,
      ),
    );
  }
}

/// Three-segment urgency meter: 1 red segment for the last day / 1 day left,
/// 2 amber for 2 days, 3 neutral beyond.
class UrgencyBar extends StatelessWidget {
  final int daysLeft;
  const UrgencyBar({super.key, required this.daysLeft});

  @override
  Widget build(BuildContext context) {
    final filled = daysLeft.clamp(1, 3);
    final color = daysLeft >= 3 ? Hud.muted : Hud.urgencyColor(daysLeft);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Container(width: 22, height: 3, color: i < filled ? color : Hud.track),
          ],
        ],
      ),
    );
  }
}

/// Tappable surface with a subtle press-scale (no ripple), honoring reduced
/// motion.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  const Pressable({super.key, required this.child, this.onTap, this.semanticLabel});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        child: AnimatedScale(
          scale: _down ? 0.98 : 1,
          duration: Hud.motion(context, 150),
          curve: Curves.easeOut,
          child: AnimatedOpacity(
            opacity: _down ? 0.85 : 1,
            duration: Hud.motion(context, 150),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// 270° arc gauge (opening at the bottom), used for the departure gauge and
/// the garage completion ring.
class ArcGauge extends StatelessWidget {
  final double value;
  final Color color;
  final double size;
  final double strokeWidth;
  final Widget? child;

  const ArcGauge({
    super.key,
    required this.value,
    required this.color,
    this.size = 44,
    this.strokeWidth = 5,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _ArcPainter(value.clamp(0.0, 1.0), color, strokeWidth),
        child: child == null ? null : Center(child: child),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double value;
  final Color color;
  final double stroke;
  _ArcPainter(this.value, this.color, this.stroke);

  static const _start = math.pi * 3 / 4; // 135°
  static const _sweep = math.pi * 3 / 2; // 270°

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(rect, _start, _sweep, false, paint..color = Hud.track);
    if (value > 0) {
      canvas.drawArc(rect, _start, _sweep * value, false, paint..color = color);
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.value != value || old.color != color || old.stroke != stroke;
}

/// Outlined filter chip; lime when selected.
class HudFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  const HudFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? Hud.accent : Hud.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Hud.motion(context, 150),
          // 32dp tall chip inside a 44dp-high row keeps a comfortable target.
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF12160A) : null,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: selected ? Hud.accentBorder : Hud.borderStrong),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
              ],
              Text(
                label.toUpperCase(),
                style: Hud.label(color: color, size: 11.5).copyWith(letterSpacing: 0.8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrolling row of [HudFilterChip]s.
class FilterBar extends StatelessWidget {
  final List<Widget> chips;
  const FilterBar({super.key, required this.chips});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Hud.gutter, vertical: 6),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }
}

/// Centered message for empty / error states, with an optional action.
class MessageState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;
  final Color iconColor;

  const MessageState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
    this.iconColor = Hud.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 32),
          const SizedBox(height: 14),
          Text(title, textAlign: TextAlign.center, style: Hud.heading(17)),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(body!, textAlign: TextAlign.center, style: Hud.sub.copyWith(fontSize: 13)),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

/// Primary lime action button (or outlined when [filled] is false).
class HudButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final IconData? icon;
  final bool busy;

  const HudButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.icon,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Hud.onAccent : Hud.text;
    return Pressable(
      onTap: busy ? null : onPressed,
      child: AnimatedContainer(
        duration: Hud.motion(context, 200),
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: filled ? Hud.accent : Hud.surface,
          borderRadius: BorderRadius.circular(Hud.radiusM),
          border: filled ? null : Border.all(color: Hud.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: filled ? fg : Hud.accent),
              )
            else if (icon != null)
              Icon(icon, size: 18, color: filled ? fg : Hud.accent),
            if (busy || icon != null) const SizedBox(width: 10),
            Flexible(
              child: Text(
                filled ? label.toUpperCase() : label,
                textAlign: TextAlign.center,
                style: Hud.heading(filled ? 15 : 14, color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gear icon button that opens the settings screen.
class SettingsButton extends StatelessWidget {
  final VoidCallback onPressed;
  const SettingsButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: AppLocalizations.of(context).settingsTooltip,
      icon: const Icon(Icons.settings_outlined, color: Hud.muted),
    );
  }
}
