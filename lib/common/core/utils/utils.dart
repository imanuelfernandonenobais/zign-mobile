import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

void clearStackAndNavigate(BuildContext context, String routeName) {
  while (GoRouter.of(context).canPop()) {
    GoRouter.of(context).pop();
  }

  GoRouter.of(context).pushReplacementNamed(routeName);
}
Color paleLilacColor() => Color(0xFFe6e8f5);

Color whiteColor() => Colors.white;

Color grayColor() => Color(0xFF878d9c);

Color darkBlackColor() => Color(0xFF141c30);

Color yellowColor() => Color(0xFFfbfb3d);

class Adapt {
  static MediaQueryData mediaQuery = MediaQueryData.fromWindow(window);
  static double _pixelRatio = mediaQuery.devicePixelRatio;

  static double onepx() {
    return 1 / _pixelRatio;
  }
}