import 'package:flutter/widgets.dart';

abstract final class XSpace {
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s6 = 6.0;
  static const s8 = 8.0;
  static const s10 = 10.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;

  static const screenPad = 16.0;
  static const cardGap = 12.0;
  static const minTouch = 44.0;
}

abstract final class XRadius {
  static const card = 20.0;
  static const sheet = 28.0;
  static const button = 14.0;
  static const pill = 12.0;
  static const chip = 999.0;
  static const small = 8.0;

  static BorderRadius get cardR => BorderRadius.circular(card);
  static BorderRadius get buttonR => BorderRadius.circular(button);
  static BorderRadius get pillR => BorderRadius.circular(pill);
  static BorderRadius get chipR => BorderRadius.circular(chip);
  static BorderRadius get smallR => BorderRadius.circular(small);
  static const sheetR = BorderRadius.vertical(top: Radius.circular(sheet));
}

abstract final class XMotion {
  static const press = Duration(milliseconds: 200);
  static const sheet = Duration(milliseconds: 300);
  static const curve = Curves.easeOut;
}

/// Fixed sizes for cards, charts and columns.
abstract final class XSize {
  static const chartHeight = 220.0;
  static const chartCardHeight = 264.0; // chart + range pills
  static const watchCardWidth = 156.0;
  static const flagCardWidth = 164.0;
  static const rankColumn = 28.0;
  static const panelHeight = 300.0; // gallery state previews
}

/// Icon sizes (Lucide, 2 px stroke). Never type a size next to an Icon.
abstract final class XIcon {
  static const sm = 16.0;
  static const md = 20.0;
  static const lg = 28.0;
  static const xl = 48.0;
}
