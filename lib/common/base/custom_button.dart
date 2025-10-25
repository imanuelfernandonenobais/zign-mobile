import 'package:flutter/material.dart';
import 'package:zign/common/core/constants/app_colors.dart';
import 'package:zign/common/core/utils/font.dart';

enum CustomButtonType {
  Primary,
  Secondary,
  Tertiary,
  SmallPrimary,
  SmallSecondary,
  TextLink,
}

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final CustomButtonType buttonType;
  final bool isEnabled;
  final Color? color;
  final IconData? icon;
  final Color? borderColor;
  final Color? textColor;
  final Color? backgroundColor;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.buttonType = CustomButtonType.Primary,
    this.isEnabled = true,
    this.color,
    this.icon,
    this.borderColor,
    this.textColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEffectivelyDisabled = !isEnabled || onPressed == null;
    final VoidCallback? effectiveOnPressed = isEffectivelyDisabled ? null : onPressed;
    final Color primaryColor = color ?? AppColors.primaryColor;
    final Color effectiveTextColor = textColor ?? (isEffectivelyDisabled ? AppColors.gray4 : Colors.white);
    final Color effectiveBgColor = backgroundColor ?? primaryColor;
    final Color effectiveBorderColor = borderColor ?? Colors.transparent;

    bool isFilled = buttonType == CustomButtonType.Primary || buttonType == CustomButtonType.SmallPrimary;
    bool isOutlined = buttonType == CustomButtonType.Secondary || buttonType == CustomButtonType.SmallSecondary;
    bool isText = buttonType == CustomButtonType.Tertiary;
    bool isTextLink = buttonType == CustomButtonType.TextLink;

    bool isLarge = buttonType == CustomButtonType.Primary || buttonType == CustomButtonType.Secondary || buttonType == CustomButtonType.Tertiary;

    final double? width = isLarge ? double.infinity : null;
    final TextStyle? textStyle = isLarge
        ? AppFont.getFont(scale: AppFontTypeScale.buttonDefault, color: effectiveTextColor)
        : AppFont.getFont(scale: AppFontTypeScale.buttonSmall, color: effectiveTextColor);

    final EdgeInsets padding = isLarge
        ? const EdgeInsets.symmetric(vertical: 12)
        : const EdgeInsets.symmetric(vertical: 8, horizontal: 12);

    if (isFilled) {
      return ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveBgColor,
          foregroundColor: effectiveTextColor,
          disabledBackgroundColor: AppColors.gray6,
          disabledForegroundColor: AppColors.gray4,
          minimumSize: Size(width ?? 0, isLarge ? 48 : 0),
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8) , side : !isEffectivelyDisabled ? BorderSide(color : effectiveBorderColor) : BorderSide.none),
          textStyle: textStyle,
          alignment: Alignment.center,
          splashFactory: InkRipple.splashFactory, // Added wave effect
        ),
        child: Text(
          text,
          style: textStyle,
        ),
      );
    }

    if (isOutlined) {
      return OutlinedButton(
        onPressed: effectiveOnPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: effectiveTextColor,
          disabledForegroundColor: AppColors.gray4,
          minimumSize: Size(width ?? 0, isLarge ? 48 : 0),
          padding: padding,
          side: BorderSide(
            color: effectiveBorderColor,
            width: 1
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: textStyle,
          splashFactory: InkRipple.splashFactory,
        ),
        child: Text(
          text,
          style: textStyle,
        ),
      );
    }

    if (isText) {
      return TextButton(
        onPressed: effectiveOnPressed,
        style: TextButton.styleFrom(
          foregroundColor: effectiveTextColor,
          disabledForegroundColor: AppColors.gray4,
          minimumSize: Size(width ?? 0, isLarge ? 48 : 0),
          padding: padding,
          textStyle: textStyle,
          splashFactory: InkRipple.splashFactory, // Added wave effect
        ),
        child: Text(
          text,
          style: textStyle,
        ),
      );
    }

    if (isTextLink) {
      final Color iconTextColor = isEffectivelyDisabled ? AppColors.gray4 : (color ?? AppColors.blue1);
      return TextButton(
        onPressed: effectiveOnPressed,
        style: TextButton.styleFrom(
          foregroundColor: iconTextColor,
          disabledForegroundColor: AppColors.gray4,
          padding: EdgeInsets.zero,
          splashFactory: InkRipple.splashFactory, // Added wave effect
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? Icons.info_outline, size: 20, color: iconTextColor),
            const SizedBox(width: 8),
            Text(
              text,
              // TODO: Change to AppFont
              style: TextStyle(
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
                decorationColor: iconTextColor,
                color: iconTextColor,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}