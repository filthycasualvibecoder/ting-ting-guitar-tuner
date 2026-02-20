import 'package:flutter/material.dart';
import '../../constants/colors.dart';

/// A recessed / inset neumorphic surface.
///
/// Uses inner shadows (simulated) to create a "pushed in" groove effect.
class NeuInset extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final bool circular;

  const NeuInset({
    super.key,
    required this.child,
    this.borderRadius = 16,
    this.padding,
    this.width,
    this.height,
    this.circular = false,
  });

  @override
  Widget build(BuildContext context) {
    final shape = circular ? BoxShape.circle : BoxShape.rectangle;

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: NeuColors.background,
        shape: shape,
        borderRadius: circular ? null : BorderRadius.circular(borderRadius),
        border: Border.all(
          color: NeuColors.shadowDark.withValues(alpha: 0.15),
          width: 1,
        ),
        boxShadow: [
          // Inner shadow simulation: dark at top-left, light at bottom-right
          BoxShadow(
            color: NeuColors.shadowDark.withValues(alpha: 0.25),
            offset: const Offset(2, 2),
            blurRadius: 5,
            spreadRadius: -2,
          ),
          BoxShadow(
            color: NeuColors.shadowLight.withValues(alpha: 0.9),
            offset: const Offset(-2, -2),
            blurRadius: 5,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}
