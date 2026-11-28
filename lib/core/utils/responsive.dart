import 'package:flutter/widgets.dart';

abstract final class Breakpoints {
  static const double wide = 720;
  static const double maxContent = 960;
}

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= Breakpoints.wide;