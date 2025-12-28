import 'package:flutter/material.dart';

enum ButtonVariant { income, expense, primary, secondary }

enum ButtonSize { sm, md, lg }

class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onTap,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.md,
    this.icon,
    this.isFullWidth = false,
  });

  final String label;
  final VoidCallback onTap;
  final ButtonVariant variant;
  final ButtonSize size;
  final IconData? icon;
  final bool isFullWidth;

  List<Color> get _gradientColors {
    switch (variant) {
      case ButtonVariant.income:
        return [
          const Color(0xFF34C759).withValues(alpha: 0.9),
          const Color(0xFF30D158).withValues(alpha: 0.8),
        ];
      case ButtonVariant.expense:
        return [
          const Color(0xFFFF375F).withValues(alpha: 0.9),
          const Color(0xFFFF453A).withValues(alpha: 0.8),
        ];
      case ButtonVariant.primary:
        return [
          const Color(0xFF007AFF).withValues(alpha: 0.9),
          const Color(0xFF5E5CE6).withValues(alpha: 0.8),
        ];
      case ButtonVariant.secondary:
        return [
          const Color(0xFF86868B).withValues(alpha: 0.9),
          const Color(0xFF8E8E93).withValues(alpha: 0.8),
        ];
    }
  }

  Color get _shadowColor {
    switch (variant) {
      case ButtonVariant.income:
        return const Color(0xFF34C759).withValues(alpha: 0.3);
      case ButtonVariant.expense:
        return const Color(0xFFFF375F).withValues(alpha: 0.3);
      case ButtonVariant.primary:
        return const Color(0xFF007AFF).withValues(alpha: 0.3);
      case ButtonVariant.secondary:
        return const Color(0xFF86868B).withValues(alpha: 0.3);
    }
  }

  EdgeInsets get _padding {
    switch (size) {
      case ButtonSize.sm:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
      case ButtonSize.md:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 14);
      case ButtonSize.lg:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 28);
    }
  }

  double get _borderRadius {
    switch (size) {
      case ButtonSize.sm:
        return 14;
      case ButtonSize.md:
        return 16;
      case ButtonSize.lg:
        return 20;
    }
  }

  double get _fontSize {
    switch (size) {
      case ButtonSize.sm:
        return 14;
      case ButtonSize.md:
        return 15;
      case ButtonSize.lg:
        return 16;
    }
  }

  double get _iconSize {
    switch (size) {
      case ButtonSize.sm:
        return 18;
      case ButtonSize.md:
        return 20;
      case ButtonSize.lg:
        return 32;
    }
  }

  double get _blurRadius {
    switch (size) {
      case ButtonSize.sm:
        return 10;
      case ButtonSize.md:
        return 12;
      case ButtonSize.lg:
        return 15;
    }
  }

  Offset get _shadowOffset {
    switch (size) {
      case ButtonSize.sm:
        return const Offset(0, 4);
      case ButtonSize.md:
        return const Offset(0, 6);
      case ButtonSize.lg:
        return const Offset(0, 8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final button = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(_borderRadius),
      child: Container(
        padding: _padding,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _gradientColors,
          ),
          borderRadius: BorderRadius.circular(_borderRadius),
          boxShadow: [
            BoxShadow(
              color: _shadowColor,
              blurRadius: _blurRadius,
              offset: _shadowOffset,
            ),
          ],
        ),
        child: size == ButtonSize.lg && icon != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: Colors.white, size: _iconSize),
                  const SizedBox(height: 12),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: _fontSize,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: _iconSize),
                    SizedBox(width: size == ButtonSize.sm ? 6 : 8),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: _fontSize,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
      ),
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }

    return button;
  }
}
