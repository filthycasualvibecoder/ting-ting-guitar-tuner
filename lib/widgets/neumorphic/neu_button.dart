import 'package:flutter/material.dart';
import '../../constants/colors.dart';

/// A pressable neumorphic button with raised → inset animation.
///
/// When pressed, the dual outer shadows collapse to simulate the button
/// sinking into the surface.
class NeuButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool isActive;
  final double? width;
  final double? height;
  final bool circular;

  const NeuButton({
    super.key,
    required this.child,
    this.onPressed,
    this.borderRadius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.isActive = false,
    this.width,
    this.height,
    this.circular = false,
  });

  @override
  State<NeuButton> createState() => _NeuButtonState();
}

class _NeuButtonState extends State<NeuButton> {
  bool _isPressed = false;

  bool get _showInset => _isPressed || widget.isActive;

  @override
  Widget build(BuildContext context) {
    final shape = widget.circular ? BoxShape.circle : BoxShape.rectangle;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onPressed?.call();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeInOut,
        width: widget.width,
        height: widget.height,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: NeuColors.background,
          shape: shape,
          borderRadius:
              widget.circular ? null : BorderRadius.circular(widget.borderRadius),
          boxShadow: _showInset
              ? [
                  // Inset shadow simulation using inner shadows
                  BoxShadow(
                    color: NeuColors.shadowDark.withValues(alpha: 0.3),
                    offset: const Offset(2, 2),
                    blurRadius: 4,
                  ),
                  BoxShadow(
                    color: NeuColors.shadowLight.withValues(alpha: 0.7),
                    offset: const Offset(-1, -1),
                    blurRadius: 3,
                  ),
                ]
              : [
                  BoxShadow(
                    color: NeuColors.shadowDark,
                    offset: const Offset(4, 4),
                    blurRadius: 8,
                  ),
                  BoxShadow(
                    color: NeuColors.shadowLight,
                    offset: const Offset(-4, -4),
                    blurRadius: 8,
                  ),
                ],
        ),
        child: Center(child: widget.child),
      ),
    );
  }
}
