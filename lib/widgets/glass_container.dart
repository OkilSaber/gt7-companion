import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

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
    this.blur = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: child,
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

class PulsingDot extends StatefulWidget {
  final Color color;
  final double size;

  const PulsingDot({super.key, required this.color, this.size = 8});

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) => Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withValues(alpha:_animation.value),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha:_animation.value * 0.6),
              blurRadius: 6,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }
}
