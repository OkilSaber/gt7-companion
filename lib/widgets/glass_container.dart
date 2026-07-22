import 'dart:ui';

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A real frosted-glass surface: blurs whatever is painted behind it and lays a
/// translucent tint + hairline border on top. Uses Flutter's built-in
/// [BackdropFilter], so it works on both the Impeller and Skia backends with no
/// external shader dependency.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color? borderColor;
  final double blur;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 20,
    this.borderColor,
    this.blur = 12,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            // Translucent so the blurred backdrop shows through as glass.
            color: const Color(0xFF1A1A2E).withValues(alpha: 0.55),
            borderRadius: radius,
            border: Border.all(
              color: borderColor ?? AppColors.glassBorder,
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class NeonBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const NeonBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha:0.6), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class GlowText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Color glowColor;
  final double glowRadius;

  const GlowText(
    this.text, {
    super.key,
    this.style,
    this.glowColor = AppColors.neonPurple,
    this.glowRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: (style ?? const TextStyle()).copyWith(
        shadows: [
          Shadow(color: glowColor.withValues(alpha:0.8), blurRadius: glowRadius),
          Shadow(color: glowColor.withValues(alpha:0.4), blurRadius: glowRadius * 2),
        ],
      ),
    );
  }
}

class StateBadge extends StatelessWidget {
  final String state;
  final bool isNew;

  const StateBadge({super.key, required this.state, this.isNew = false});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      children: [
        if (isNew)
          const NeonBadge(
            label: 'NEW',
            color: AppColors.neonCyan,
            icon: Icons.star_rounded,
          ),
        NeonBadge(
          label: _label,
          color: _color,
          icon: _icon,
        ),
      ],
    );
  }

  String get _label {
    switch (state) {
      case 'soldout':
        return 'SOLD OUT';
      case 'limited':
        return 'LIMITED';
      default:
        return 'AVAILABLE';
    }
  }

  Color get _color {
    switch (state) {
      case 'soldout':
        return AppColors.stateSoldOut;
      case 'limited':
        return AppColors.stateLimited;
      default:
        return AppColors.stateNormal;
    }
  }

  IconData get _icon {
    switch (state) {
      case 'soldout':
        return Icons.block_rounded;
      case 'limited':
        return Icons.bolt_rounded;
      default:
        return Icons.check_circle_rounded;
    }
  }
}

class RegionFlag extends StatelessWidget {
  final String region;

  const RegionFlag({super.key, required this.region});

  @override
  Widget build(BuildContext context) {
    return Text(
      AppColors.regionFlag(region),
      style: const TextStyle(fontSize: 14),
    );
  }
}
