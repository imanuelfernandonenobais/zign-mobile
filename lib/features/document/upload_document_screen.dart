import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/widgets/bottom_sheet_dialog_status.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/dashed_painter.dart';
import 'package:zign/core/base/base_page.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/utils/utils.dart';
import 'package:zign/features/document/bloc/document_bloc.dart';
import 'package:zign/features/document/bloc/document_event.dart';
import 'package:zign/features/document/bloc/document_state.dart';
import 'package:zign/features/document/components/file_preview_card.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/injection.dart';
import 'package:zign/languages/app_localizations.dart';

class UploadDocumentScreen extends StatefulWidget {
  @override
  State<UploadDocumentScreen> createState(){
    return _UploadDocumentScreenState();
  }
}

class _UploadDocumentScreenState extends State<UploadDocumentScreen> {
  File? _selectedFilePath;
  bool newFile = false;
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocProvider(
      create : (context) => getIt<DocumentBloc>(),
      child : BlocListener<DocumentBloc , DocumentState>(
        listener : (context , state){
          final loc = AppLocalizations.of(context);
          if(state.loading.status == ProcessingStatus.processing){
            BottomSheetDialogStatus.show(
              context,
              icon : getAssets(Assets.icons.icHourglass).toSvgPicture(width : 120 , height : 120),
              titleText: Text(
                loc?.uploadDocLoadingTitle ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.uploadDocLoadingDesc ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                textAlign: TextAlign.center,
              )
            );
          } else if(state.loading.status == ProcessingStatus.success){
            newFile = true;
            BottomSheetDialogStatus.dismiss(context);
            BottomSheetDialogStatus.show(
              context,
              icon: getAssets(Assets.icons.icSign).toSvgPicture(width : 120 , height : 120),
              titleText: Text(
                loc?.uploadDocSignTitle ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.uploadDocSignDesc ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                textAlign: TextAlign.center,
              ),
              primaryButton: CustomButton(
                onPressed: (){
                  //TODO Sign document immediately
                },
                text : loc?.uploadDocSignYes ?? ""
              ),
              secondaryButton: CustomButton(
                onPressed: (){
                  Navigator.pop(context);
                  _backWithStatus();
                },
                text : loc?.uploadDocSignLater ?? "",
                buttonType: CustomButtonType.Secondary,
                borderColor: AppColors.primaryColor,
                textColor: AppColors.primaryColor,
              )
            );
          } else if(state.loading.status == ProcessingStatus.failure){
            BottomSheetDialogStatus.dismiss(context);
            BottomSheetDialogStatus.show(
              context,
              icon : getAssets(Assets.icons.icFailed).toSvgPicture(width : 120 , height : 120),
              titleText: Text(
                loc?.uploadDocFailedTitle ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.uploadDocFailedDesc ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                textAlign: TextAlign.center,
              )
            );
          }
        },
        child : BlocBuilder<DocumentBloc , DocumentState>(
          builder : (context , state){
            return BasePage(
                safeTop: false,
                hideAppBar: true,
                safeBottom: true,
                backButtonColor: AppColors.primaryColor,
                titleColor: AppColors.primaryColor,
                title: loc?.uploadDocumentHeaderTitle ?? "",
                onLeftClick: (){
                  _backWithStatus();
                },
                onBackPressed: (){
                  _backWithStatus();
                  return false;
                },
                child : Container(
                    padding : EdgeInsets.only(
                        top : MediaQuery.of(context).viewPadding.top + 20,
                        bottom : 10,
                        left : 20 , right : 20
                    ),
                    child : Stack(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            InkWell(
                                onTap:(){
                                  Navigator.pop(context);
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
                        _buildPdfPickerPreview(),
                        Positioned(
                            bottom : 0,
                            left : 0,
                            right : 0,
                            child : CustomButton(
                                isEnabled: _selectedFilePath != null,
                                onPressed: (){
                                  context.read<DocumentBloc>()
                                      .add(UploadDocumentEvent(filePath: _selectedFilePath!.path));
                                },
                                text : loc?.uploadButton ?? ""
                            )
                        )
                      ],
                    )
                )
            );
          }
        )
      )
    );
  }
  void _backWithStatus(){
    context.pop({
      AppConstants.newFile : newFile
    });
  }
  Widget _buildPdfPickerPreview(){
    final loc = AppLocalizations.of(context);
    if(_selectedFilePath != null){
      return FilePreviewCard(
        filePath: _selectedFilePath!.path,
        fileDate: DateTime.now(),
        onDelete: (){
          setState(() {
            _selectedFilePath = null;
          });
        },
        onTap: () {
          print("Preview ditekan, bisa buka full screen viewer");
        },
      );
    }
    return Center(
        child : Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () async {
                final resultStorage = await checkAndRequestStoragePermission();
                if(!resultStorage){
                  showPermissionRejectedSheet(context);
                } else {
                  _pickAndUploadFile();
                }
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
                          child : Padding(
                              padding : const EdgeInsets.symmetric(horizontal: 16),
                              child : Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                      Icons.file_copy,
                                      color : AppColors.primaryColor,
                                      size : 30
                                  ),
                                  const SizedBox(height : 8),
                                  Text(
                                    loc?.uploadDocumentHin ?? "",
                                    style : AppFont.getFont(scale: AppFontTypeScale.bodySmall , color : AppColors.gray1),
                                    textAlign: TextAlign.center,
                                  )
                                ],
                              )
                          )
                      )
                    ],
                  )
              ),
            ),
            const SizedBox(height : 16),
          ],
        )
    );
  }
  Future<void> _pickAndUploadFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        setState(() {
          _selectedFilePath = file;
        });
        //TODO Uplaod to the server
      }
    } catch (e) {
      print("Error picking file: $e");
      _showSnackBar("Gagal memilih file", isError: true);
    }
  }
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }
}