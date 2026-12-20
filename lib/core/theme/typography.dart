import 'package:flutter/material.dart';
import 'colors.dart';

/// Space Grotesk for numbers/headings, Inter for reading text.
/// Both are bundled variable fonts (assets/fonts, declared in pubspec): no
/// runtime download. The `wght` axis is set explicitly so weights render
/// the same on every platform.
abstract final class XText {
  static const _grotesk = 'SpaceGrotesk';
  static const _inter = 'Inter';
  static const _tabular = [FontFeature.tabularFigures()];

  static const display = TextStyle(
    fontFamily: _grotesk, fontSize: 44, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)],
    letterSpacing: -0.88, height: 1.1, color: XColors.text,
    fontFeatures: _tabular,
  );
  static const h1 = TextStyle(
    fontFamily: _grotesk, fontSize: 28, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)],
    height: 1.2, color: XColors.text,
  );
  static const h2 = TextStyle(
    fontFamily: _grotesk, fontSize: 20, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)],
    height: 1.3, color: XColors.text,
  );
  static const number = TextStyle(
    fontFamily: _grotesk, fontSize: 22, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)],
    height: 1.2, color: XColors.text, fontFeatures: _tabular,
  );
  /// Big number inside a sheet (health detail).
  static const displayM = TextStyle(
    fontFamily: _grotesk, fontSize: 36, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)],
    letterSpacing: -0.72, height: 1.1, color: XColors.text,
    fontFeatures: _tabular,
  );
  /// Smaller number: market strip prices.
  static const numberS = TextStyle(
    fontFamily: _grotesk, fontSize: 20, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)],
    height: 1.2, color: XColors.text, fontFeatures: _tabular,
  );
  /// Price on a stock row.
  static const price = TextStyle(
    fontFamily: _grotesk, fontSize: 17, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)],
    height: 1.4, color: XColors.text, fontFeatures: _tabular,
  );
  /// Text inside buttons.
  static const button = TextStyle(
    fontFamily: _inter, fontSize: 16, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)],
    height: 1.4, color: XColors.text,
  );
  static const bodyL = TextStyle(
    fontFamily: _inter, fontSize: 17, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)],
    height: 1.4, color: XColors.text,
  );
  static const body = TextStyle(
    fontFamily: _inter, fontSize: 15, fontWeight: FontWeight.w400, fontVariations: [FontVariation('wght', 400)],
    height: 1.45, color: XColors.textSecondary,
  );
  static const label = TextStyle(
    fontFamily: _inter, fontSize: 13, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)],
    height: 1.4, color: XColors.textMuted,
  );
  static const caption = TextStyle(
    fontFamily: _inter, fontSize: 12, fontWeight: FontWeight.w500, fontVariations: [FontVariation('wght', 500)],
    height: 1.4, color: XColors.textFaint,
  );
  static const overline = TextStyle(
    fontFamily: _inter, fontSize: 12, fontWeight: FontWeight.w600, fontVariations: [FontVariation('wght', 600)],
    letterSpacing: 0.96, height: 1.4, color: XColors.info,
  );
}
