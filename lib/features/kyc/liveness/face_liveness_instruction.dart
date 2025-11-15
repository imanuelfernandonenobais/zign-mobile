import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/core/base/base_page.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/languages/app_localizations.dart';

class FaceLivenessVerification extends StatefulWidget {
  @override
  State<FaceLivenessVerification> createState(){
    return _FaceLivenessVerificationState();
  }
}

class _FaceLivenessVerificationState extends State<FaceLivenessVerification> {
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BasePage(
        hideAppBar: true,
        safeTop : true,
        safeBottom: true,
        child : Container(
            padding : const EdgeInsets.symmetric(horizontal: 20 , vertical: 20),
            child : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    loc?.faceVerifyScreenTitle ?? "",
                    style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                ),
                Expanded(
                    child : Center(
                        child : Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            getAssets(Assets.icons.userVerification).toSvgPicture(width : 120 , height : 120),
                            Text(
                                loc?.faceVerifyTitle ?? "",
                                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                            ),
                            const SizedBox(height : 8),
                            Text(
                                loc?.faceVerifyDesc ?? "",
                                style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
                            )
                          ],
                        )
                    )
                ),
                Row(
                  children: [
                    Expanded(
                        child : CustomButton(
                          onPressed: (){
                            context.pushNamed("mainScreen");
                          },
                          text : loc?.ktpVerifySkip ?? "",
                          buttonType: CustomButtonType.Secondary,
                          textColor: AppColors.primaryColor,
                          borderColor: AppColors.primaryColor,
                        )
                    ),
                    const SizedBox(width : 8),
                    Expanded(
                        child : CustomButton(
                            onPressed: (){
                              context.pushNamed("faceVerification");
                            },
                            text : loc?.ktpVerifyNow ?? ""
                        )
                    ),
                  ],
                )
              ],
            )
        )
    );
  }
}