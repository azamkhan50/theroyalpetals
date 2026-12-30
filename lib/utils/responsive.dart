import 'package:flutter/material.dart';

class R {
  static double w(BuildContext context) => MediaQuery.of(context).size.width;
  static double h(BuildContext context) => MediaQuery.of(context).size.height;
  static bool isTablet(BuildContext context) => w(context) >= 600;

  static int gridCols(BuildContext context) {
    final width = w(context);
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  static double productCardWidth(BuildContext context) => w(context) * 0.42;
  static double productCardImageHeight(BuildContext context) => w(context) * 0.36;
  static double productListHeight(BuildContext context) => productCardImageHeight(context) + 90;
}
