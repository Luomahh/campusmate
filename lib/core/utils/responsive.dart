import 'package:flutter/material.dart';

enum ScreenType { mobile, tablet, desktop }

class Responsive {
  static ScreenType of(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= 1200) return ScreenType.desktop;
    if (w >= 600) return ScreenType.tablet;
    return ScreenType.mobile;
  }

  static bool isMobile(BuildContext context) => of(context) == ScreenType.mobile;
  static bool isTablet(BuildContext context) => of(context) == ScreenType.tablet;
  static bool isDesktop(BuildContext context) => of(context) == ScreenType.desktop;

  static T value<T>(BuildContext context, {required T mobile, T? tablet, T? desktop}) {
    final t = of(context);
    if (t == ScreenType.desktop && desktop != null) return desktop;
    if (t == ScreenType.tablet && tablet != null) return tablet;
    if (t == ScreenType.tablet && desktop != null) return desktop;
    return mobile;
  }

  static double hPad(BuildContext context) =>
      value(context, mobile: 16.0, tablet: 28.0, desktop: 48.0);

  static int gridCols(BuildContext context) =>
      value(context, mobile: 2, tablet: 3, desktop: 4);
}
