import 'package:material_ui/material_ui.dart';

abstract final class AppLayout {
  static const pagePadding = EdgeInsets.all(16);
  static const categoryPadding = EdgeInsets.all(12);
  static const navigationPadding = EdgeInsets.fromLTRB(16, 8, 16, 12);
  static const textInputPadding = EdgeInsets.fromLTRB(16, 0, 16, 16);
  static const progressPadding = EdgeInsets.symmetric(horizontal: 20);
  static const instructionPadding = EdgeInsets.fromLTRB(16, 0, 16, 12);
  static const choicePadding = EdgeInsets.fromLTRB(12, 0, 12, 12);
  static const categoryIconSize = 32.0;
  static const categoryWidth = 240.0;
  static const categoryHeight = 152.0;
  static const gridSpacing = 12.0;
  static const resultMaxWidth = 480.0;
  static const smallGap = 8.0;
  static const progressGap = 10.0;
  static const labelSpacing = 16.0;
  static const pageDuration = Duration(milliseconds: 260);
  static const progressDuration = Duration(milliseconds: 240);
}
