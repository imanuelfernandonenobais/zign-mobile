// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get zignTagLine => 'Your Signature is anywhere';

  @override
  String get signUpTitle => 'Sign Up';

  @override
  String get signUpTagLine => 'Start signing your documents digitally — fast, secure, and hassle-free.';

  @override
  String get signUpPrivacyTerms => 'By Sign Up, I agree to zign’s Privacy Policy and Terms & Conditions';

  @override
  String get signUpPrivacy => 'Privacy Policy';

  @override
  String get signUpTerms => 'Terms & Conditions';

  @override
  String get placeholderName => 'Name';

  @override
  String get placeholderMail => 'Email';

  @override
  String get placeholderPassword => 'Password';

  @override
  String get signInTitle => 'Sign In';

  @override
  String get signInTagLine => 'Sign in and continue signing your documents effortlessly.';

  @override
  String get signInDirectSignUp => 'Don\'t have an account? Sign Up';

  @override
  String get signInToSignUp => 'Sign Up';

  @override
  String get emailInputError => 'Hmm… that email doesn’t look right. Try again?';

  @override
  String get mailVerificationTitle => 'Email Verification';

  @override
  String get mailVerificationOtp => 'OTP';

  @override
  String get mailVerificationOtpDesc => 'Check your email address. We have sent otp number to your email address.';

  @override
  String get continueText => 'Continue';

  @override
  String get ktpVerifyScreenTitle => 'ID Verification';

  @override
  String get ktpVerifyTitle => 'Hold On, Quick ID Check';

  @override
  String get ktpVerifyDesc => 'We just need to verify your ID to keep your digital signature valid and secure. It’s quick — just one step to confirm it’s really you.';

  @override
  String get ktpVerifyNow => 'Verify Now';

  @override
  String get ktpVerifySkip => 'Skip for later';

  @override
  String get faceVerifyScreenTitle => 'Face Liveness Verification';

  @override
  String get faceVerifyTitle => 'Quick Face Check';

  @override
  String get faceVerifyDesc => 'We just need to verify your face to make sure it’s really you signing. It’s fast — just one step to keep your e-sign process safe and valid.';

  @override
  String get ktpVerifyScanTitle => 'Place your KTP inside the frame';

  @override
  String get cameraPermissionTitle => 'Zign would like to access your camera';

  @override
  String get cameraPermissionDesc => 'Allow this permission for this application to verify your identity';

  @override
  String get cameraPermissionEnable => 'Enable Camera';

  @override
  String get uploadDocumentHeaderTitle => 'Upload Document';

  @override
  String get uploadButton => 'Upload';

  @override
  String get submitText => 'Submit';

  @override
  String get retakeText => 'Retake';

  @override
  String get cancelText => 'Cancel';
}
