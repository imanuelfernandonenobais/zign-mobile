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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool enabledButton = false;
  String? mailErrorText = null;
  String? _passwordErrorText = null;

  @override
  void initState(){
    super.initState();
    _nameController.addListener(_validateNameController);
    _mailController.addListener(_validateMailController);
    _passwordController.addListener(_validatePassController);
  }
  String? _validatePassword(String password) {
    final loc = AppLocalizations.of(context);
    if (password.isEmpty) {
      return null;
    }
    if (password.length < 8) {
      return loc?.passMin8Chars ?? "";
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return loc?.passMin1UpperCase;
    }
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) {
      return loc?.passMin1SpecialChar;
    }

    return null;
  }
  void _validateNameController(){
    _enableDisableContinueButton();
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
    setState(() {
      _passwordErrorText = _validatePassword(_passwordController.text);
    });
    _enableDisableContinueButton();
  }

  void _enableDisableContinueButton(){
    final isPasswordValid = _validatePassword(_passwordController.text) == null;

    if(_nameController.text.isNotEmpty &&
        (_mailController.text.isNotEmpty && Validator.validate(context, _mailController.text, ValidatorType.email)) &&
        (_passwordController.text.isNotEmpty && isPasswordValid)
    ){
      setState(() {
        enabledButton = true;
      });
    } else {
      setState(() {
        enabledButton = false;
      });
    }
  }

  Widget _buildContinueButton(BuildContext context , AuthState state){
    final loc = AppLocalizations.of(context);

    Widget defaultContinue = CustomButton(
        isEnabled: enabledButton,
        onPressed: (){
          if (enabledButton) {
            context.read<AuthBloc>().add(AuthRegisterEvent(
                email : _mailController.text,
                password: _passwordController.text,
                confirm_password: _passwordController.text,
                name: _nameController.text
            ));
            //context.pushNamed("mailVerification" , extra: _mailController.text);
          }
        },
        text: loc?.continueText ?? "");
    return Padding(
        padding : const EdgeInsets.only(top : 6),
        child : defaultContinue
    );
  }

  @override
  void dispose() {
    _nameController.removeListener(_validateNameController);
    _mailController.removeListener(_validateMailController);
    _passwordController.removeListener(_validatePassController);
    _nameController.dispose();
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
                    loc?.registerLoadingTitle ?? "",
                    style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                    textAlign: TextAlign.center,
                  ),
                  subtitleText: Text(
                    loc?.registerLoadingDesc ?? "",
                    style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
                    textAlign: TextAlign.center,
                  )
                );
              } else if(state.loading.status == ProcessingStatus.success){
                BottomSheetDialogStatus.dismiss(context);
                await Future.delayed(const Duration(milliseconds: 300));
                context.pushNamed("mailVerification" , extra: VerificationType(
                  verificationTypes: VerificationTypes.REGISTER,
                  email : _mailController.text
                ));
              } else if(state.loading.status == ProcessingStatus.failure){
                BottomSheetDialogStatus.dismiss(context);
                BottomSheetDialogStatus.show(
                    context,
                    icon : getAssets(Assets.icons.icMailTaken).toSvgPicture(width : 120 , height : 120),
                    titleText: Text(
                        loc?.registerFailedTitle ?? "",
                        textAlign: TextAlign.center,
                        style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
                    ),
                    subtitleText: Text(
                        loc?.registerFailedDesc ?? "",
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
                          child : SingleChildScrollView(
                              padding : const EdgeInsets.symmetric(horizontal: 20 , vertical: 20),
                              child : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      loc?.signUpTitle ?? "",
                                      style : AppFont.getFont(scale: AppFontTypeScale.titleLarge)
                                  ),
                                  const SizedBox(height : 8),
                                  Text(
                                      loc?.signUpTagLine ?? "",
                                      style : AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium)
                                  ),
                                  const SizedBox(height : 24),
                                  CustomTextField(controller : _nameController , placeholderText: loc?.placeholderName ?? ""),
                                  const SizedBox(height : 16),
                                  CustomTextField(controller : _mailController , placeholderText: loc?.placeholderMail ?? "", errorText: mailErrorText , keyboardType: TextInputType.emailAddress),
                                  const SizedBox(height : 16),
                                  CustomTextField(
                                    controller : _passwordController ,
                                    isPassword: true ,
                                    placeholderText: loc?.placeholderPassword ?? "",
                                    keyboardType: TextInputType.visiblePassword,
                                    errorText: _passwordErrorText,
                                  ),
                                  const SizedBox(height : 8),
                                  _buildPasswordRequirements(_passwordController.text),
                                  const SizedBox(height : 8),
                                  LinkableText(
                                    text: loc?.signUpPrivacyTerms ?? "",
                                    linkTexts: [
                                      loc?.signUpPrivacy ?? "",
                                      loc?.signUpTerms ?? ""
                                    ],
                                    onLinkTap: (index, text) {
                                      debugPrint('Tapped link at index $index: "$text"');

                                    },
                                  ),
                                  const SizedBox(height : 8),
                                  _buildContinueButton(context , state)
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

  Widget _buildPasswordRequirements(String password) {
    final loc = AppLocalizations.of(context);
    final bool hasMinLength = password.length >= 8;
    final bool hasUpperCase = RegExp(r'[A-Z]').hasMatch(password);
    final bool hasSpecialChar = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);

    Widget buildRequirementItem(String text, bool isValid) {
      return Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Row(
          children: [
            Icon(
              isValid ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isValid ? Colors.green : Colors.grey,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: isValid ? Colors.green : Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildRequirementItem(loc?.min8Chars ?? "", hasMinLength),
        buildRequirementItem(loc?.min1UpperCase ?? "", hasUpperCase),
        buildRequirementItem(loc?.min1SpecialChar ?? "", hasSpecialChar),
      ],
    );
  }
}