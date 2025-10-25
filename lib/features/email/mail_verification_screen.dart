import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/base/custom_textfield.dart';
import 'package:zign/common/core/utils/font.dart';
import 'package:zign/languages/app_localizations.dart';

class MailVerificationScreen extends StatefulWidget {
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
                  context.pushNamed("ktpVerify");
                },
                text : loc?.continueText ?? ""
              )
            ],
          )
        )
      )
    );
  }
}