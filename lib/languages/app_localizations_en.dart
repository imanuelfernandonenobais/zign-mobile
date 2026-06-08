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
  String get storagePermissionTitle => 'Zign would like to access your storage to save this file';

  @override
  String get storagePermissionDesc => 'Allow this permission for this application to save your file';

  @override
  String get storagePermissionEnable => 'Allow storage';

  @override
  String get storageDeniedTitle => 'Oops, no storage access';

  @override
  String get storageDeniedDesc => 'Please give the permission for accessing the storage to save your file';

  @override
  String get uploadDocumentHeaderTitle => 'Upload Document';

  @override
  String get uploadButton => 'Upload';

  @override
  String get uploadDocLoadingTitle => 'Working on It';

  @override
  String get uploadDocLoadingDesc => 'Your file on its way';

  @override
  String get uploadDocFailedTitle => 'Oops! Upload Error';

  @override
  String get uploadDocFailedDesc => 'We couldn’t finish the upload. Wanna retry?';

  @override
  String get uploadDocSignTitle => 'Time to sign!';

  @override
  String get uploadDocSignDesc => 'Your file’s in — you can sign it right away.';

  @override
  String get uploadDocSignYes => 'Sign now';

  @override
  String get uploadDocSignLater => 'Sign later';

  @override
  String get signDocTitle => 'Document signing';

  @override
  String get singingDocumentChoose => 'Choose the signature';

  @override
  String get signingDocumentText => 'Sign it!';

  @override
  String get uploadSignatureHeaderTitle => 'Write Signature';

  @override
  String get uploadSignatureButton => 'Upload';

  @override
  String get uploadSignLoadingTitle => 'Hang Tight';

  @override
  String get uploadSignLoadingDesc => 'We’re adding your signature…';

  @override
  String get uploadSignFailedTitle => 'Oops! Something Went Wrong';

  @override
  String get uploadSignFailedDesc => 'We couldn’t upload your signature. Try again?';

  @override
  String get uploadSignTitle => 'Time to use it!';

  @override
  String get uploadSignDesc => 'Your signature is in — you can use it to sign your document';

  @override
  String get uploadSignYes => 'Use now';

  @override
  String get uploadSignLater => 'Use later';

  @override
  String get hello => 'Hello';

  @override
  String get min8Chars => 'Minimum 8 Characters';

  @override
  String get min1UpperCase => 'At Least 1 Uppercase Letter (A–Z)';

  @override
  String get min1SpecialChar => 'At Least 1 Special Character (!@#\$...)';

  @override
  String get passMin8Chars => 'Password must have at least 8 characters.';

  @override
  String get passMin1UpperCase => 'Password must have at least 1 uppercase letter.';

  @override
  String get passMin1SpecialChar => 'Password must have at least 1 special character.';

  @override
  String get loginLoadingTitle => 'Logging In…';

  @override
  String get loginLoadingDesc => 'Hang on a sec, we’re checking your account.';

  @override
  String get loginFailedTitle => 'Oops, Couldn\'t Log In';

  @override
  String get loginFailedDesc => 'Something didn’t go through. Let’s try again.';

  @override
  String get registerLoadingTitle => 'Setting Up Your Account…';

  @override
  String get registerLoadingDesc => 'Hang tight! We’re getting everything ready for you.';

  @override
  String get registerFailedTitle => 'Oops, this email is already in use';

  @override
  String get registerFailedDesc => 'It looks like this email is already registered. Try using a different one, okay?';

  @override
  String get otpLoadingTitle => 'Checking OTP';

  @override
  String get otpLoadingDesc => 'Please wait, almost done.';

  @override
  String get otpFailedTitle => 'That didn’t work';

  @override
  String get otpFailedDesc => 'The OTP seems incorrect or has expired.';

  @override
  String get ktpLoadingTitle => 'Scanning Your ID…';

  @override
  String get ktpLoadingDesc => 'Hold on a moment! We\'re extracting the details.';

  @override
  String get ktpScanFailedTitle => 'KTP Can\'t Be Read';

  @override
  String get ktpScanFailedDesc => 'We couldn\'t detect any data from your KTP. Please try taking another photo.';

  @override
  String get ktpTiedTitle => 'KTP Already Used';

  @override
  String get ktpTiedDesc => 'It looks like this KTP has been used before. If you think this is a mistake, contact us.';

  @override
  String get faceLoadingTitle => 'Checking Your Face…';

  @override
  String get faceLoadingDesc => 'Hang tight, this’ll be quick.';

  @override
  String get faceFailedTitle => 'Oops… Face Not Detected';

  @override
  String get faceFailedDesc => 'Try again and make sure your face is clearly visible.';

  @override
  String get faceSmile => 'Please smile';

  @override
  String get faceBlink => 'Please blink';

  @override
  String get faceLookLeft => 'Please look left';

  @override
  String get faceLookRight => 'Please look right';

  @override
  String get faceHoldStill => 'Please look straight and hold still';

  @override
  String get uploadDocumentHin => 'Click here to choose your PDF document';

  @override
  String get todayLabel => 'Today';

  @override
  String get yesterdayLabel => 'Yesterday';

  @override
  String get retry => 'Retry';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get signatureTitle => 'Signatures';

  @override
  String get profileTitle => 'Profile';

  @override
  String get signDocumentLoadingTitle => 'Applying Your Signature…';

  @override
  String get signDocumentLoadingDesc => 'Almost done! Your document is being processed.';

  @override
  String get signDocumentFailedTitle => 'Failed to Apply Signature';

  @override
  String get signDocumentFailedDesc => 'An error occurred while processing your document. Please try again.';

  @override
  String get signDocumentSuccessTitle => 'Document Signed Successfully';

  @override
  String get signDocumentSuccessDesc => 'Your digital signature has been successfully applied.';

  @override
  String get signDocumentSuccessButton => 'Yayyy!';

  @override
  String get submitText => 'Submit';

  @override
  String get retakeText => 'Retake';

  @override
  String get cancelText => 'Cancel';

  @override
  String get cameraDeniedTitle => 'Oops, no camera access';

  @override
  String get cameraDeniedDesc => 'Please enable your camera access in your settings to finish verification';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get clearText => 'Clear';

  @override
  String get qrCodeInvalid => 'QR code invalid';
}
