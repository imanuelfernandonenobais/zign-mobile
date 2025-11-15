import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/base/custom_textfield.dart';
import 'package:zign/common/base/linkable_text.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/utils/validator.dart';
import 'package:zign/common/widgets/bottom_sheet_dialog_status.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/features/auth/bloc/auth_bloc.dart';
import 'package:zign/features/auth/bloc/auth_event.dart';
import 'package:zign/features/auth/bloc/auth_state.dart';
import 'package:zign/features/email/mail_verification_screen.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/injection.dart';
import 'package:zign/languages/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState(){
    return _LoginScreenState();
  }
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _mailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool enabledButton = false;

  String? mailErrorText = null;
  @override
  void initState(){
    super.initState();
    _mailController.addListener(_validateMailController);
    _passwordController.addListener(_validatePassController);
  }
  void _validateMailController(){
    final loc = AppLocalizations.of(context);
    final emailValid = Validator.validate(context , _mailController.text , ValidatorType.email);
    if(_mailController.text.isNotEmpty && !emailValid){
      setState(() {
        mailErrorText = loc?.emailInputError ?? "";
      });
    } else {
      setState(() {
        mailErrorText = null;
      });
    }
    _enableDisableContinueButton();
  }
  void _validatePassController(){
    _enableDisableContinueButton();
  }

  void _enableDisableContinueButton(){
    if((_mailController.text.isNotEmpty && Validator.validate(context, _mailController.text, ValidatorType.email)) &&
        _passwordController.text.isNotEmpty){
      setState(() {
        enabledButton = true;
      });
    } else {
      setState(() {
        enabledButton = false;
      });
    }
  }

  @override
  void dispose() {
    _mailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return BlocProvider(
      create : (context) => getIt<AuthBloc>(),
      child : BlocListener<AuthBloc , AuthState>(
        listener : (context , state) async {
          if(state.loading.status == ProcessingStatus.processing){
            BottomSheetDialogStatus.show(
                context,
                icon: getAssets(Assets.icons.icHourglass).toSvgPicture(width : 120 , height : 120),
                titleText: Text(
                  loc?.loginLoadingTitle ?? "",
                  style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                  textAlign: TextAlign.center,
                ),
                subtitleText: Text(
                  loc?.loginLoadingDesc ?? "",
                  style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                  textAlign: TextAlign.center,
                )
            );
          } else if(state.loading.status == ProcessingStatus.success){
            BottomSheetDialogStatus.dismiss(context);
            await Future.delayed(const Duration(milliseconds: 300));
            context.pushNamed("mailVerification" , extra: VerificationType(
                verificationTypes: VerificationTypes.LOGIN,
                email : _mailController.text
            ));
          } else if(state.loading.status == ProcessingStatus.failure){
            BottomSheetDialogStatus.dismiss(context);
            BottomSheetDialogStatus.show(
                context,
                icon : getAssets(Assets.icons.icMailTaken).toSvgPicture(width : 120 , height : 120),
                titleText: Text(
                    loc?.loginFailedTitle ?? "",
                    textAlign: TextAlign.center,
                    style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                ),
                subtitleText: Text(
                    loc?.loginFailedDesc ?? "",
                    textAlign: TextAlign.center,
                    style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault)
                ),
                primaryButton: CustomButton(
                    onPressed: () async {
                      await BottomSheetDialogStatus.dismiss(context);
                    },
                    text : loc?.retry ?? ""
                )
            );
          }
        },
        child : BlocBuilder<AuthBloc , AuthState>(
          builder : (context , state){
            return Scaffold(
                body : SafeArea(
                    child : Container(
                        padding : const EdgeInsets.symmetric(horizontal: 20 , vertical: 20),
                        child : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                loc?.signInTitle ?? "",
                                style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                            ),
                            const SizedBox(height : 8),
                            Text(
                                loc?.signInTagLine ?? "",
                                style : AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium)
                            ),
                            const SizedBox(height : 24),
                            CustomTextField(controller : _mailController , placeholderText: loc?.placeholderMail ?? "", errorText: mailErrorText , keyboardType: TextInputType.emailAddress,),
                            const SizedBox(height : 16),
                            CustomTextField(controller : _passwordController , isPassword: true , placeholderText: loc?.placeholderPassword ?? "", keyboardType: TextInputType.visiblePassword,),
                            const SizedBox(height : 16),
                            CustomButton(
                                isEnabled: enabledButton,
                                onPressed: (){
                                  context.read<AuthBloc>()
                                      .add(AuthLoginEvent(email: _mailController.text, password: _passwordController.text));
                                },
                                text : loc?.continueText ?? ""
                            ),
                            const SizedBox(height : 8),
                            LinkableText(
                              text: loc?.signInDirectSignUp ?? "",
                              fontTypeScale: AppFontTypeScale.bodyDefaultMedium,
                              linkTexts: [
                                loc?.signInToSignUp ?? ""
                              ],
                              onLinkTap: (index , text){
                                if(index == 0){
                                  context.pushNamed("register");
                                }
                              },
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