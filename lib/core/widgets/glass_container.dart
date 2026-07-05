import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.margin,
    this.blur = 20.0,
    this.opacity,
    this.borderOpacity,
    this.shape = BoxShape.rectangle,
    this.color,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blur;
  final double? opacity;
  final double? borderOpacity;
  final BoxShape shape;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final defaultOpacity = isDark ? 0.85 : 0.75;
    final defaultBorderOpacity = isDark ? 0.08 : 0.15;
    final baseColor = color ?? (isDark ? AppColors.surfaceDark : Colors.white);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: shape == BoxShape.circle ? null : (borderRadius ?? BorderRadius.zero),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius ?? (shape == BoxShape.circle ? BorderRadius.circular(1000) : BorderRadius.zero),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              shape: shape,
              borderRadius: shape == BoxShape.circle ? null : (borderRadius ?? BorderRadius.zero),
              color: baseColor.withValues(alpha: opacity ?? defaultOpacity),
              border: Border.all(
                color: (isDark ? Colors.white : AppColors.textPrimaryLight)
                    .withValues(alpha: borderOpacity ?? defaultBorderOpacity),
                width: 1.0,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
