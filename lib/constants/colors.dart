import 'package:flutter/material.dart';

/// Neumorphic design palette.
class NeuColors {
  NeuColors._();

  /// Base background color for all neumorphic surfaces.
  static const Color background = Color(0xFFE0E5EC);

  /// Dark shadow (bottom-right).
  static const Color shadowDark = Color(0xFFA3B1C6);

  /// Light shadow (top-left).
  static const Color shadowLight = Color(0xFFFFFFFF);

  /// Text primary color.
  static const Color textPrimary = Color(0xFF2D3748);

  /// Text secondary / muted color.
  static const Color textSecondary = Color(0xFF718096);

  /// Subtle border for inset surfaces.
  static const Color insetBorder = Color(0xFFCBD5E0);
}

/// Colors representing the three tuning states.
class TuneColors {
  TuneColors._();

  /// Flat / too low.
  static const Color flat = Color(0xFFFBBF24);     // yellow

  /// Sharp / too high.
  static const Color sharp = Color(0xFFF87171);    // red

  /// In tune / perfect.
  static const Color inTune = Color(0xFF4ADE80);   // green

  /// Idle / no input.
  static const Color idle = Color(0xFFA0AEC0);     // muted gray
}
