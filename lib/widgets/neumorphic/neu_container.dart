import 'package:flutter/material.dart';
import '../../constants/colors.dart';

/// A raised neumorphic surface widget.
///
/// Creates a "pushed out" 3-D appearance using dual box shadows
/// (dark bottom-right, light top-left) on the neumorphic background.
class NeuContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double shadowOffset;
  final double blurRadius;
  final Color? color;
  final double? width;
  final double? height;
  final bool circular;

  const NeuContainer({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.padding,
    this.margin,
    this.shadowOffset = 6,
    this.blurRadius = 12,
    this.color,
    this.width,
    this.height,
    this.circular = false,
  });

  @override
  Widget build(BuildContext context) {
    final shape = circular
        ? BoxShape.circle
        : BoxShape.rectangle;

    return Container(
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? NeuColors.background,
        shape: shape,
        borderRadius: circular ? null : BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: NeuColors.shadowDark,
            offset: Offset(shadowOffset, shadowOffset),
            blurRadius: blurRadius,
          ),
          BoxShadow(
            color: NeuColors.shadowLight,
            offset: Offset(-shadowOffset, -shadowOffset),
            blurRadius: blurRadius,
          ),
        ],
      ),
      child: child,
    );
  }
}
