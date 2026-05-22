import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final double opacity;
  final Color? borderColor;
  final Color? glowColor;
  final Gradient? gradient;
  final bool hasBorder;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.blur = 20,
    this.opacity = 0.1,
    this.borderColor,
    this.glowColor,
    this.gradient,
    this.hasBorder = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.white : AppColors.darkBg;
    final effectiveBorderColor = borderColor ?? (isDark ? AppColors.darkBorder : AppColors.lightBorder);
    final effectiveGlow = glowColor;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: margin ?? EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: gradient ??
                  LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      bgColor.withValues(alpha: isDark ? 0.05 : 0.1),
                      bgColor.withValues(alpha: isDark ? 0.02 : 0.05),
                    ],
                  ),
              border: hasBorder
                  ? Border.all(color: effectiveBorderColor.withValues(alpha: 0.3), width: 0.5)
                  : null,
              boxShadow: effectiveGlow != null
                  ? [
                      BoxShadow(
                        color: effectiveGlow.withValues(alpha: 0.08),
                        blurRadius: 20,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: Container(
                padding: padding ?? const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  color: (isDark ? AppColors.darkCard : AppColors.lightCard).withValues(alpha: 0.7),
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

class GlowingButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color? color;
  final bool expanded;

  const GlowingButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.color,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final btnColor = color ?? AppColors.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Container(
            width: expanded ? double.infinity : null,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  btnColor,
                  btnColor.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: btnColor.withValues(alpha: 0.3),
                  blurRadius: 16,
                  spreadRadius: 0,
                ),
                BoxShadow(
                  color: btnColor.withValues(alpha: 0.15),
                  blurRadius: 32,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 10),
                ],
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
