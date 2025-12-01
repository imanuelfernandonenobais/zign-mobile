import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/base/custom_textfield.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/widgets/bottom_sheet_dialog_status.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/utils/secure_storage.dart';
import 'package:zign/features/email/bloc/mail_bloc.dart';
import 'package:zign/features/email/bloc/mail_event.dart';
import 'package:zign/features/email/bloc/mail_state.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/injection.dart';
import 'package:zign/languages/app_localizations.dart';

enum VerificationTypes {
  LOGIN,
  REGISTER
}

class VerificationType {
  final VerificationTypes verificationTypes;
  final String email;
  VerificationType({required this.verificationTypes , required this.email});
}


class MailVerificationScreen extends StatefulWidget {
  final VerificationType verificationType;
  MailVerificationScreen({required this.verificationType});
  @override
  State<MailVerificationScreen> createState(){
    return _MailVerificationScreenState();
  }
}

class _MailVerificationScreenState extends State<MailVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool enabledButton = false;
  @override
  void initState(){
    super.initState();
    _otpController.addListener(_otpListener);
  }
  void _otpListener(){
    setState(() {
      enabledButton = _otpController.text.isNotEmpty;
    });
  }
  @override
  void dispose(){
    _otpController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocProvider(
      create : (context) => getIt<MailBloc>(),
      child : BlocListener<MailBloc , MailState>(
        listener : (context , state) async {
          if(state.loading.status == ProcessingStatus.processing){
            BottomSheetDialogStatus.show(
              context,
              icon: getAssets(Assets.icons.icHourglass).toSvgPicture(width : 120 , height : 120),
              titleText: Text(
                loc?.otpLoadingTitle ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.otpLoadingDesc ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                textAlign: TextAlign.center,
              )
            );
          } else if(state.loading.status == ProcessingStatus.success){
            BottomSheetDialogStatus.dismiss(context);
            await SecureStorage().writeBool(AppConstants.IS_LOGGED_IN, true);
            await Future.delayed(const Duration(milliseconds: 300));
            if(widget.verificationType.verificationTypes == VerificationTypes.REGISTER){
              context.pushNamed("ktpVerify");
            } else {
              context.goNamed("mainScreen");
            }
          } else if(state.loading.status == ProcessingStatus.failure){
            BottomSheetDialogStatus.dismiss(context);
            BottomSheetDialogStatus.show(
              context,
              icon : getAssets(Assets.icons.icFailed).toSvgPicture(width : 120 , height : 120),
              titleText: Text(
                loc?.otpFailedTitle ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                textAlign: TextAlign.center,
              ),
              subtitleText: Text(
                loc?.otpFailedDesc ?? "",
                style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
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
        child : BlocBuilder<MailBloc , MailState>(
          builder : (context , state){
            return Scaffold(
                body : SafeArea(
                    child : Container(
                        padding : const EdgeInsets.symmetric(horizontal: 20 , vertical: 20),
                        child : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                loc?.mailVerificationTitle ?? "",
                                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                            ),
                            const SizedBox(height : 24),
                            CustomTextField(
                              controller: _otpController,
                              placeholderText: loc?.mailVerificationOtp ?? "",
                            ),
                            const SizedBox(height : 8),
                            Text(
                                loc?.mailVerificationOtpDesc ?? "",
                                style : AppFont.getFont(scale: AppFontTypeScale.caption)
                            ),
                            const SizedBox(height : 16),
                            CustomButton(
                                isEnabled: enabledButton,
                                onPressed: (){
                                  context.read<MailBloc>().add(MailVerifyOtpEvent(email: widget.verificationType.email, otp: _otpController.text));
                                  //context.pushNamed("ktpVerify");
                                },
                                text : loc?.continueText ?? ""
                            )
                          ],
                        )
                    )
                )
            );
          }
        )
      )
    );
  }
}