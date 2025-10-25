import 'package:flutter/material.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/base/custom_textfield.dart';
import 'package:zign/common/base/linkable_text.dart';
import 'package:zign/common/core/constants/app_colors.dart';
import 'package:zign/common/core/utils/font.dart';
import 'package:zign/common/core/utils/validator.dart';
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

  @override
  void initState(){
    super.initState();
    _nameController.addListener(_validateNameController);
    _mailController.addListener(_validateMailController);
    _passwordController.addListener(_validatePassController);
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
    _enableDisableContinueButton();
  }

  void _enableDisableContinueButton(){
    if(_nameController.text.isNotEmpty && (_mailController.text.isNotEmpty && Validator.validate(context, _mailController.text, ValidatorType.email)) &&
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
    _nameController.dispose();
    _mailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
      body : SafeArea(
        child : Container(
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
              CustomTextField(controller : _passwordController , placeholderText: loc?.placeholderPassword ?? "", keyboardType: TextInputType.visiblePassword),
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
              CustomButton(
                  isEnabled: enabledButton,
                  onPressed: (){

                  },
                  text : loc?.continueText ?? ""
              ),
            ],
          )
        )
      )
    );
  }
}