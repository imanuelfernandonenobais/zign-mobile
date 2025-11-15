import 'package:flutter/material.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/core/constants/app_colors.dart';
import 'package:zign/common/core/utils/font.dart';
import 'package:zign/common/widgets/bottom_sheet_manager.dart';

class BottomSheetDialogStatus extends StatelessWidget {
  final Widget? icon;
  final Widget? titleText;
  final Widget? subtitleText;
  final CustomButton? primaryButton;
  final CustomButton? secondaryButton;
  const BottomSheetDialogStatus({super.key , this.icon, this.titleText , this.subtitleText, this.primaryButton , this.secondaryButton});

  static void show(
      BuildContext context,
      {
        Widget? icon,
        Widget? titleText,
        Widget? subtitleText,
        CustomButton? primaryButton,
        CustomButton? secondaryButton,
        Function? onShow,
        isDismissible = false,
      }
      ) async {
    BottomSheetManager.showBottomSheet(
        bottomSheet: () {
          final bottomSheet = showModalBottomSheet(
            isDismissible: isDismissible,
            enableDrag: false,
            isScrollControlled: true,
            context: context,
            backgroundColor: Colors.transparent,
            builder: (_) => BottomSheetDialogStatus(icon : icon , titleText: titleText , subtitleText: subtitleText , primaryButton: primaryButton , secondaryButton: secondaryButton,),
          );
          onShow?.call();
          return bottomSheet;
        }
    );
  }

  static Future<void> dismiss(BuildContext context , {int? delayInMills}) async {
    return await BottomSheetManager.dismiss(context , delayInMills: delayInMills);
  }

  static void showDefault(
      BuildContext context,
      {
        Widget? icon,
        required String title,
        required String subtitle,
        CustomButton? primaryButton,
        CustomButton? secondaryButton,
        Function? onShow,
        isDismissible = false
      }
      ) async {
    BottomSheetManager.showBottomSheet(
        bottomSheet: () {
          final bottomSheet = showModalBottomSheet(
            isDismissible: isDismissible,
            isScrollControlled: true,
            enableDrag: false,
            context: context,
            backgroundColor: Colors.transparent,
            builder: (_) => BottomSheetDialogStatus(
                icon : icon,
                titleText: Text(title, textAlign: TextAlign.center, style: AppFont.getFont(scale: AppFontTypeScale.titleLarge)),
                subtitleText: Text(subtitle, textAlign: TextAlign.center, style: AppFont.getFont(scale: AppFontTypeScale.bodyDefault)),
                primaryButton: primaryButton,
                secondaryButton: secondaryButton
            ),
          );
          onShow?.call();
          return bottomSheet;
        }
    );

  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return SafeArea(
      top: false,
      bottom: false,
      child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
          ),
          child: SingleChildScrollView(
            child : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 2,
                  decoration: BoxDecoration(
                    color: AppColors.gray6,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                if(icon != null)
                  Padding(
                      padding : const EdgeInsets.only(top : 45),
                      child : icon
                  ),
                if(titleText != null)
                  Padding(
                      padding : const EdgeInsets.only(top : 24),
                      child : titleText
                  ),
                if(subtitleText != null)
                  Padding(
                      padding : const EdgeInsets.only(top : 8),
                      child : subtitleText
                  ),
                if(primaryButton != null)
                  Padding(
                      padding : const EdgeInsets.only(top : 24),
                      child : primaryButton
                  ),
                if(secondaryButton != null)
                  Padding(
                      padding : const EdgeInsets.only(top : 8),
                      child : secondaryButton
                  ),
                SizedBox(height: 16 + bottomPadding),
              ],
            ),
          )
      ),
    );
  }
}