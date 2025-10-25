import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/core/constants/app_colors.dart';
import 'package:zign/common/core/utils/assets_id.dart';
import 'package:zign/common/core/utils/font.dart';
import 'package:zign/common/dashed_painter.dart';
import 'package:zign/core/base/base_page.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/languages/app_localizations.dart';

class UploadDocumentScreen extends StatefulWidget {
  @override
  State<UploadDocumentScreen> createState(){
    return _UploadDocumentScreenState();
  }
}

class _UploadDocumentScreenState extends State<UploadDocumentScreen> {
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BasePage(
      safeTop: false,
      hideAppBar: true,
      safeBottom: true,
      backButtonColor: AppColors.primaryColor,
      titleColor: AppColors.primaryColor,
      title: loc?.uploadDocumentHeaderTitle ?? "",
      child : Container(
        padding : EdgeInsets.only(
          top : MediaQuery.of(context).viewPadding.top + 20,
          bottom : MediaQuery.of(context).viewPadding.bottom + 20,
          left : 20 , right : 20
        ),
        child : Stack(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                InkWell(
                    onTap:(){

                    },
                    child : getAssets(Assets.icons.arrowBackIconBlack).toSvgPicture(width: 20 , height: 20 , color : AppColors.primaryColor)
                ),
                const SizedBox(width : 16),
                Text(
                  loc?.uploadDocumentHeaderTitle ?? "",
                  style : AppFont.getFont(scale: AppFontTypeScale.titleDefault , color : AppColors.primaryColor)
                )
              ],
            ),
            Center(
                child : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: (){

                      },
                      child : SizedBox(
                          width : MediaQuery.of(context).size.width,
                          height : 150,
                          child : Stack(
                            children: [
                              SizedBox(
                                width : MediaQuery.of(context).size.width,
                                height : 150,
                                child : CustomPaint(
                                  painter: DashedPainter(
                                    color: AppColors.primaryColor,
                                    strokeWidth: 2,
                                    dashWidth: 8,
                                    dashSpace: 8,
                                    radius: 10.0,
                                  ),
                                ),
                              ),
                              Center(
                                  child : Icon(
                                      Icons.file_copy,
                                      color : AppColors.primaryColor,
                                      size : 30
                                  )
                              )
                            ],
                          )
                      ),
                    ),
                    const SizedBox(height : 16),
                    CustomButton(
                      onPressed: (){

                      },
                      text : loc?.uploadButton ?? ""
                    )
                  ],
                )
            ),
          ],
        )
      )
    );
  }
}