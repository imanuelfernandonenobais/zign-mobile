import 'dart:io';
import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart'; // Tambahkan ini untuk simpan file sementara
import 'package:syncfusion_flutter_signaturepad/signaturepad.dart'; // Tambahkan ini

import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/widgets/bottom_sheet_dialog_status.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/constants/app_colors.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/core/base/base_page.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/utils/utils.dart';
import 'package:zign/features/document/bloc/document_bloc.dart';
import 'package:zign/features/document/bloc/document_event.dart';
import 'package:zign/features/document/bloc/document_state.dart';
import 'package:zign/features/signature/bloc/upload_sign_bloc.dart';
import 'package:zign/features/signature/bloc/upload_sign_event.dart';
import 'package:zign/features/signature/bloc/upload_sign_state.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/injection.dart';
import 'package:zign/languages/app_localizations.dart';

class UploadSignatureScreen extends StatefulWidget {
  @override
  State<UploadSignatureScreen> createState() {
    return _UploadSignatureScreenState();
  }
}

class _UploadSignatureScreenState extends State<UploadSignatureScreen> {
  final GlobalKey<SfSignaturePadState> _signaturePadKey = GlobalKey();
  bool _hasSigned = false;
  bool newFile = false;
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocProvider(
      create: (context) => getIt<UploadSignBloc>(),
      child: BlocListener<UploadSignBloc, UploadSignState>(
        listener: (context, state) {
          final loc = AppLocalizations.of(context);
          if (state.loading.status == ProcessingStatus.processing) {
            BottomSheetDialogStatus.show(
              context,
              icon: getAssets(Assets.icons.icHourglass)
                  .toSvgPicture(width: 120, height: 120),
              titleText: Text(
                loc?.uploadSignLoadingTitle ?? "",
                style: AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.uploadSignLoadingDesc ?? "",
                style: AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                textAlign: TextAlign.center,
              ),
            );
          } else if (state.loading.status == ProcessingStatus.success) {
            newFile = true;
            BottomSheetDialogStatus.dismiss(context);
            BottomSheetDialogStatus.show(
              context,
              icon: getAssets(Assets.icons.icSign)
                  .toSvgPicture(width: 120, height: 120),
              titleText: Text(
                loc?.uploadSignTitle ?? "",
                style: AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.uploadSignDesc ?? "",
                style: AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                textAlign: TextAlign.center,
              ),
              primaryButton: CustomButton(
                onPressed: () {
                  // Logic selanjutnya
                },
                text: loc?.uploadSignYes ?? "",
              ),
              secondaryButton: CustomButton(
                onPressed: () {
                  Navigator.pop(context);
                  _backWithStatus();
                },
                text: loc?.uploadSignLater ?? "",
                buttonType: CustomButtonType.Secondary,
                borderColor: AppColors.primaryColor,
                textColor: AppColors.primaryColor,
              ),
            );
          } else if (state.loading.status == ProcessingStatus.failure) {
            BottomSheetDialogStatus.dismiss(context);
            BottomSheetDialogStatus.show(
              context,
              icon: getAssets(Assets.icons.icFailed)
                  .toSvgPicture(width: 120, height: 120),
              titleText: Text(
                loc?.uploadSignFailedTitle ?? "",
                style: AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.uploadSignFailedDesc ?? "",
                style: AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                textAlign: TextAlign.center,
              ),
              primaryButton: CustomButton(
                onPressed: (){
                  Navigator.pop(context);
                },
                text : loc?.retry ?? ""
              )
            );
          }
        },
        child: BlocBuilder<UploadSignBloc, UploadSignState>(
          builder: (context, state) {
            return BasePage(
              safeTop: false,
              hideAppBar: true,
              safeBottom: true,
              backButtonColor: AppColors.primaryColor,
              titleColor: AppColors.primaryColor,
              title: loc?.uploadSignatureHeaderTitle ?? "",
              onLeftClick: () {
                _backWithStatus();
              },
              onBackPressed: () {
                _backWithStatus();
                return false;
              },
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).viewPadding.top + 20,
                  bottom: 10,
                  left: 20,
                  right: 20,
                ),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: getAssets(Assets.icons.arrowBackIconBlack)
                                  .toSvgPicture(
                                  width: 20,
                                  height: 20,
                                  color: AppColors.primaryColor),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              loc?.uploadSignatureHeaderTitle ?? "Buat Tanda Tangan",
                              style: AppFont.getFont(
                                  scale: AppFontTypeScale.titleDefault,
                                  color: AppColors.primaryColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        Expanded(
                          child: _buildSignaturePadArea(loc),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),

                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: CustomButton(
                        isEnabled: _hasSigned,
                        onPressed: () async {
                          await _handleSaveAndUpload(context);
                        },
                        text: loc?.uploadButton ?? "Simpan & Upload",
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _backWithStatus(){
    context.pop({AppConstants.newFile: newFile});
  }

  Widget _buildSignaturePadArea(AppLocalizations? loc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SfSignaturePad(
                key: _signaturePadKey,
                backgroundColor: Colors.transparent,
                strokeColor: Colors.black,
                minimumStrokeWidth: 2.0,
                maximumStrokeWidth: 4.0,
                // Callback saat user mulai menggambar
                onDrawStart: () {
                  if (!_hasSigned) {
                    setState(() {
                      _hasSigned = true;
                    });
                  }
                  return false;
                },
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        InkWell(
          onTap: () {
            _signaturePadKey.currentState?.clear();
            setState(() {
              _hasSigned = false;
            });
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.refresh, color: AppColors.primaryColor, size: 20),
              const SizedBox(width: 4),
              Text(
                loc?.clearText ?? "",
                style: AppFont.getFont(
                    scale: AppFontTypeScale.bodyDefault,
                    color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleSaveAndUpload(BuildContext currentContext) async {
    try {
      ui.Image image = await _signaturePadKey.currentState!.toImage(pixelRatio: 3.0);

      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData != null) {
        Uint8List pngBytes = byteData.buffer.asUint8List();

        final tempDir = await getTemporaryDirectory();
        final file = await File('${tempDir.path}/signature_${DateTime.now().millisecondsSinceEpoch}.png').create();
        await file.writeAsBytes(pngBytes);
        currentContext.read<UploadSignBloc>().add(UploadSignatureEvent(filePath: file.path));
      }
    } catch (e) {
      debugPrint("Error saving signature: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal memproses tanda tangan")),
      );
    }
  }
}