import 'package:flutter/material.dart';
import 'package:zign/common/core/constants/app_colors.dart';

enum AppFontSize {
  xxs,
  xs,
  sm,
  base,
  lg,
  xl,
  xxl,
  xxxl,
  xxxxl
}

enum AppFontWeight {
  light,
  regular,
  medium,
  bold,
  extraBold
}

enum AppFontDecoration {
  normal,
  underline,
  strikethrough
}

enum AppFontTypeScale {
  amount,
  titleLarge,
  titleDefault,
  titleSmall,
  bodyLarge,
  bodyDefault,
  bodyDefaultMedium,
  bodySmall,
  caption,
  tag,
  buttonDefault,
  buttonSmall,
  buttonTextLink,
  buttonTextLinkSmall,
  buttonTextLinkCaption
}

class AppFont {
  static TextStyle? getFont({
    required AppFontTypeScale scale,
    AppFontDecoration? decoration,
    Color? decorationColor,
    Color? color
  }) {
    switch (scale) {
      case AppFontTypeScale.amount:
        return _getFont(
            size: AppFontSize.xxxxl,
            weight: AppFontWeight.bold,
            lineHeight: AppFontSize.xxxl,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.titleLarge:
        return _getFont(
            size: AppFontSize.xxl,
            weight: AppFontWeight.bold,
            lineHeight: AppFontSize.xl,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.titleDefault:
        return _getFont(
            size: AppFontSize.base,
            weight: AppFontWeight.bold,
            lineHeight: AppFontSize.base,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.titleSmall:
        return _getFont(
            size: AppFontSize.sm,
            weight: AppFontWeight.bold,
            lineHeight: AppFontSize.sm,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.bodyLarge:
        return _getFont(
            size: AppFontSize.lg,
            weight: AppFontWeight.regular,
            lineHeight: AppFontSize.lg,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.bodyDefault:
        return _getFont(
            size: AppFontSize.base,
            weight: AppFontWeight.regular,
            lineHeight: AppFontSize.base,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.bodyDefaultMedium:
        return _getFont(
            size: AppFontSize.base,
            weight: AppFontWeight.medium,
            lineHeight: AppFontSize.base,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.bodySmall:
        return _getFont(
            size: AppFontSize.sm,
            weight: AppFontWeight.regular,
            lineHeight: AppFontSize.sm,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.caption:
        return _getFont(
            size: AppFontSize.xs,
            weight: AppFontWeight.regular,
            lineHeight: AppFontSize.xs,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.tag:
        return _getFont(
            size: AppFontSize.xxs,
            weight: AppFontWeight.regular,
            lineHeight: AppFontSize.xxs,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.buttonDefault:
        return _getFont(
            size: AppFontSize.base,
            weight: AppFontWeight.bold,
            lineHeight: AppFontSize.base,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.buttonSmall:
        return _getFont(
            size: AppFontSize.base,
            weight: AppFontWeight.medium,
            lineHeight: AppFontSize.base,
            decoration: decoration,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.buttonTextLink:
        return _getFont(
            size: AppFontSize.base,
            weight: AppFontWeight.regular,
            lineHeight: AppFontSize.base,
            decoration: decoration ?? AppFontDecoration.underline,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.buttonTextLinkSmall:
        return _getFont(
            size: AppFontSize.sm,
            weight: AppFontWeight.regular,
            lineHeight: AppFontSize.sm,
            decoration: decoration ?? AppFontDecoration.underline,
            decorarationColor: decorationColor,
            color: color
        );
      case AppFontTypeScale.buttonTextLinkCaption:
        return _getFont(
            size: AppFontSize.xs,
            weight: AppFontWeight.regular,
            lineHeight: AppFontSize.xs,
            decoration: decoration ?? AppFontDecoration.underline,
            decorarationColor: decorationColor,
            color: color
        );
    }
  }

  static TextStyle _getFont({
    required AppFontSize size,
    required AppFontWeight weight,
    AppFontSize? lineHeight,
    AppFontDecoration? decoration,
    Color? decorarationColor,
    Color? color
  }) {
    return TextStyle(
      fontSize: _getFontSize(size),
      fontWeight: _getWeight(weight),
      decoration: _getDecoration(decoration),
      height: _getLineHeight(size, lineHeight ?? size),
      color: color ?? AppColors.black1
    );
  }

  static double _getFontSize(AppFontSize size) {
    switch (size) {
      case AppFontSize.xxs:
        return 10;
      case AppFontSize.xs:
        return 12;
      case AppFontSize.sm:
        return 14;
      case AppFontSize.base:
        return 16;
      case AppFontSize.lg:
        return 18;
      case AppFontSize.xl:
        return 20;
      case AppFontSize.xxl:
        return 24;
      case AppFontSize.xxxl:
        return 28;
      case AppFontSize.xxxxl:
        return 32;
    }
  }

  static FontWeight _getWeight(AppFontWeight weight) {
    switch (weight) {
      case AppFontWeight.light:
        return FontWeight.w200;
      case AppFontWeight.regular:
        return FontWeight.w400;
      case AppFontWeight.medium:
        return FontWeight.w500;
      case AppFontWeight.bold:
        return FontWeight.w700;
      case AppFontWeight.extraBold:
        return FontWeight.w900;
    }
  }

  static TextDecoration? _getDecoration(AppFontDecoration? decoration) {
    switch (decoration) {
      case AppFontDecoration.underline:
        return TextDecoration.underline;
      case AppFontDecoration.strikethrough:
        return TextDecoration.lineThrough;
      default:
        return null;
    }
  }

  static double? _getLineHeight(AppFontSize? fontSize, AppFontSize lineHeight) {
    double expectedFontSize = _getFontSize(fontSize ?? AppFontSize.base);
    double expectedLineHeight = 0;

    switch (lineHeight) {
      case AppFontSize.xxs:
        expectedLineHeight = 12;
        break;
      case AppFontSize.xs:
        expectedLineHeight = 16;
        break;
      case AppFontSize.sm:
        expectedLineHeight = 20;
        break;
      case AppFontSize.base:
        expectedLineHeight = 24;
        break;
      case AppFontSize.lg:
        expectedLineHeight = 28;
        break;
      case AppFontSize.xl:
        expectedLineHeight = 32;
        break;
      case AppFontSize.xxl:
        expectedLineHeight = 36;
        break;
      case AppFontSize.xxxl:
      case AppFontSize.xxxxl:
        expectedLineHeight = 40;
        break;
    }

    return expectedLineHeight / expectedFontSize;
  }
}