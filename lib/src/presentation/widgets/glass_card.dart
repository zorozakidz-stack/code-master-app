import 'dart:ui';
import 'package:flutter/material.dart';
import '../../config/theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final bool showShadow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.onTap,
    this.borderColor,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Mission 2: Radius 24
    final radius = borderRadius ?? 24.0; 

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        // Mission 2: Shadows
        boxShadow: showShadow ? AppTheme.getCardShadow(isDark) : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Container(
                // Mission 1: Card Padding 20dp
                padding: padding ?? const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  // Mission 2: Backgrounds
                  color: isDark 
                      ? AppTheme.surfaceDark.withValues(alpha: 0.8) 
                      : Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(radius),
                  // Mission 2: Border
                  border: Border.all(
                    color: borderColor ?? (isDark 
                        ? Colors.white.withValues(alpha: 0.1) 
                        : Colors.black.withValues(alpha: 0.05)),
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
