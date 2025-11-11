import 'dart:ui';

import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  /// The widget to display inside the glass container.
  final Widget child;

  /// The padding inside the container.
  /// Defaults to 16.0 on all sides.
  final EdgeInsets? padding;

  /// The margin outside the container.
  /// Defaults to 14.0 on the bottom.
  final EdgeInsets? margin;

  /// The width of the container.
  /// Defaults to `double.infinity`.
  final double? width;

  /// The height of the container.
  final double? height;

  /// The border radius of the container.
  /// Defaults to 14.0.
  final double borderRadius;

  /// An optional tap callback.
  final VoidCallback? onTap;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderRadius = 14.0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // This is the glass decoration, pulled from your SettingsPage
    // and made theme-aware.
    final glassDecoration = BoxDecoration(
      color: theme.colorScheme.onSurface.withOpacity(0.07),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: theme.colorScheme.onSurface.withOpacity(0.1)),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: GestureDetector(
          // Added GestureDetector to support onTap
          onTap: onTap,
          child: Container(
            width: width ?? double.infinity,
            height: height,
            // Use provided margin or a default
            margin: margin ?? const EdgeInsets.only(bottom: 14),
            // Use provided padding or a default
            padding: padding ?? const EdgeInsets.all(16.0),
            decoration: glassDecoration,
            child: child,
          ),
        ),
      ),
    );
  }
}
