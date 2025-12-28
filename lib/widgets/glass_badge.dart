import 'dart:ui';
import 'package:flutter/material.dart';

enum BadgeVariant { success, destructive, neutral, info }

enum BadgeSize { sm, md, lg }

class GlassBadge extends StatelessWidget {
  const GlassBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.neutral,
    this.size = BadgeSize.md,
    this.solid = false,
    this.icon,
  });

  final String label;
  final BadgeVariant variant;
  final BadgeSize size;
  final bool solid;
  final IconData? icon;

  Color get _baseColor {
    switch (variant) {
      case BadgeVariant.success:
        return const Color(0xFF34C759);
      case BadgeVariant.destructive:
        return const Color(0xFFFF375F);
      case BadgeVariant.info:
        return const Color(0xFF007AFF);
      case BadgeVariant.neutral:
        return const Color(0xFF86868B);
    }
  }

  double get _fontSize {
    switch (size) {
      case BadgeSize.sm:
        return 10;
      case BadgeSize.md:
        return 11;
      case BadgeSize.lg:
        return 13;
    }
  }

  EdgeInsets get _padding {
    switch (size) {
      case BadgeSize.sm:
        return const EdgeInsets.symmetric(horizontal: 6, vertical: 3);
      case BadgeSize.md:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 4);
      case BadgeSize.lg:
        return const EdgeInsets.symmetric(horizontal: 10, vertical: 6);
    }
  }

  BorderRadius get _radius {
    switch (size) {
      case BadgeSize.sm:
        return BorderRadius.circular(5);
      case BadgeSize.md:
        return BorderRadius.circular(6);
      case BadgeSize.lg:
        return BorderRadius.circular(8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: _fontSize + 3,
            color: solid ? Colors.white : _baseColor,
          ),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: TextStyle(
            fontSize: _fontSize,
            fontWeight: FontWeight.w600,
            color: solid ? Colors.white : _baseColor,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );

    // MODE SOLID
    if (solid) {
      return Container(
        padding: _padding,
        decoration: BoxDecoration(color: _baseColor, borderRadius: _radius),
        child: content,
      );
    }

    // MODE LIQUID GLASS
    return ClipRRect(
      borderRadius: _radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          padding: _padding,
          decoration: BoxDecoration(
            color: _baseColor.withValues(alpha: .15),
            borderRadius: _radius,
          ),
          child: content,
        ),
      ),
    );
  }
}
