import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'languages/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id')
  ];

  /// No description provided for @zignTagLine.
  ///
  /// In en, this message translates to:
  /// **'Your Signature is anywhere'**
  String get zignTagLine;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUpTitle;

  /// No description provided for @signUpTagLine.
  ///
  /// In en, this message translates to:
  /// **'Start signing your documents digitally — fast, secure, and hassle-free.'**
  String get signUpTagLine;

  /// No description provided for @signUpPrivacyTerms.
  ///
  /// In en, this message translates to:
  /// **'By Sign Up, I agree to zign’s Privacy Policy and Terms & Conditions'**
  String get signUpPrivacyTerms;

  /// No description provided for @signUpPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get signUpPrivacy;

  /// No description provided for @signUpTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms & Conditions'**
  String get signUpTerms;

  /// No description provided for @placeholderName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get placeholderName;

  /// No description provided for @placeholderMail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get placeholderMail;

  /// No description provided for @placeholderPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get placeholderPassword;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInTitle;

  /// No description provided for @signInTagLine.
  ///
  /// In en, this message translates to:
  /// **'Sign in and continue signing your documents effortlessly.'**
  String get signInTagLine;

  /// No description provided for @signInDirectSignUp.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign Up'**
  String get signInDirectSignUp;

  /// No description provided for @signInToSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signInToSignUp;

  /// No description provided for @emailInputError.
  ///
  /// In en, this message translates to:
  /// **'Hmm… that email doesn’t look right. Try again?'**
  String get emailInputError;

  /// No description provided for @mailVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Verification'**
  String get mailVerificationTitle;

  /// No description provided for @mailVerificationOtp.
  ///
  /// In en, this message translates to:
  /// **'OTP'**
  String get mailVerificationOtp;

  /// No description provided for @mailVerificationOtpDesc.
  ///
  /// In en, this message translates to:
  /// **'Check your email address. We have sent otp number to your email address.'**
  String get mailVerificationOtpDesc;

  /// No description provided for @continueText.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueText;

  /// No description provided for @ktpVerifyScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'ID Verification'**
  String get ktpVerifyScreenTitle;

  /// No description provided for @ktpVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Hold On, Quick ID Check'**
  String get ktpVerifyTitle;

  /// No description provided for @ktpVerifyDesc.
  ///
  /// In en, this message translates to:
  /// **'We just need to verify your ID to keep your digital signature valid and secure. It’s quick — just one step to confirm it’s really you.'**
  String get ktpVerifyDesc;

  /// No description provided for @ktpVerifyNow.
  ///
  /// In en, this message translates to:
  /// **'Verify Now'**
  String get ktpVerifyNow;

  /// No description provided for @ktpVerifySkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for later'**
  String get ktpVerifySkip;

  /// No description provided for @faceVerifyScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Face Liveness Verification'**
  String get faceVerifyScreenTitle;

  /// No description provided for @faceVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick Face Check'**
  String get faceVerifyTitle;

  /// No description provided for @faceVerifyDesc.
  ///
  /// In en, this message translates to:
  /// **'We just need to verify your face to make sure it’s really you signing. It’s fast — just one step to keep your e-sign process safe and valid.'**
  String get faceVerifyDesc;

  /// No description provided for @ktpVerifyScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Place your KTP inside the frame'**
  String get ktpVerifyScanTitle;

  /// No description provided for @cameraPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Zign would like to access your camera'**
  String get cameraPermissionTitle;

  /// No description provided for @cameraPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow this permission for this application to verify your identity'**
  String get cameraPermissionDesc;

  /// No description provided for @cameraPermissionEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable Camera'**
  String get cameraPermissionEnable;

  /// No description provided for @storagePermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Zign would like to access your storage to save this file'**
  String get storagePermissionTitle;

  /// No description provided for @storagePermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow this permission for this application to save your file'**
  String get storagePermissionDesc;

  /// No description provided for @storagePermissionEnable.
  ///
  /// In en, this message translates to:
  /// **'Allow storage'**
  String get storagePermissionEnable;

  /// No description provided for @storageDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Oops, no storage access'**
  String get storageDeniedTitle;

  /// No description provided for @storageDeniedDesc.
  ///
  /// In en, this message translates to:
  /// **'Please give the permission for accessing the storage to save your file'**
  String get storageDeniedDesc;

  /// No description provided for @uploadDocumentHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload Document'**
  String get uploadDocumentHeaderTitle;

  /// No description provided for @uploadButton.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadButton;

  /// No description provided for @uploadDocLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Working on It'**
  String get uploadDocLoadingTitle;

  /// No description provided for @uploadDocLoadingDesc.
  ///
  /// In en, this message translates to:
  /// **'Your file on its way'**
  String get uploadDocLoadingDesc;

  /// No description provided for @uploadDocFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Oops! Upload Error'**
  String get uploadDocFailedTitle;

  /// No description provided for @uploadDocFailedDesc.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t finish the upload. Wanna retry?'**
  String get uploadDocFailedDesc;

  /// No description provided for @uploadDocSignTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to sign!'**
  String get uploadDocSignTitle;

  /// No description provided for @uploadDocSignDesc.
  ///
  /// In en, this message translates to:
  /// **'Your file’s in — you can sign it right away.'**
  String get uploadDocSignDesc;

  /// No description provided for @uploadDocSignYes.
  ///
  /// In en, this message translates to:
  /// **'Sign now'**
  String get uploadDocSignYes;

  /// No description provided for @uploadDocSignLater.
  ///
  /// In en, this message translates to:
  /// **'Sign later'**
  String get uploadDocSignLater;

  /// No description provided for @signDocTitle.
  ///
  /// In en, this message translates to:
  /// **'Document signing'**
  String get signDocTitle;

  /// No description provided for @singingDocumentChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the signature'**
  String get singingDocumentChoose;

  /// No description provided for @signingDocumentText.
  ///
  /// In en, this message translates to:
  /// **'Sign it!'**
  String get signingDocumentText;

  /// No description provided for @uploadSignatureHeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Write Signature'**
  String get uploadSignatureHeaderTitle;

  /// No description provided for @uploadSignatureButton.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadSignatureButton;

  /// No description provided for @uploadSignLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Hang Tight'**
  String get uploadSignLoadingTitle;

  /// No description provided for @uploadSignLoadingDesc.
  ///
  /// In en, this message translates to:
  /// **'We’re adding your signature…'**
  String get uploadSignLoadingDesc;

  /// No description provided for @uploadSignFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Oops! Something Went Wrong'**
  String get uploadSignFailedTitle;

  /// No description provided for @uploadSignFailedDesc.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t upload your signature. Try again?'**
  String get uploadSignFailedDesc;

  /// No description provided for @uploadSignTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to use it!'**
  String get uploadSignTitle;

  /// No description provided for @uploadSignDesc.
  ///
  /// In en, this message translates to:
  /// **'Your signature is in — you can use it to sign your document'**
  String get uploadSignDesc;

  /// No description provided for @uploadSignYes.
  ///
  /// In en, this message translates to:
  /// **'Use now'**
  String get uploadSignYes;

  /// No description provided for @uploadSignLater.
  ///
  /// In en, this message translates to:
  /// **'Use later'**
  String get uploadSignLater;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @min8Chars.
  ///
  /// In en, this message translates to:
  /// **'Minimum 8 Characters'**
  String get min8Chars;

  /// No description provided for @min1UpperCase.
  ///
  /// In en, this message translates to:
  /// **'At Least 1 Uppercase Letter (A–Z)'**
  String get min1UpperCase;

  /// No description provided for @min1SpecialChar.
  ///
  /// In en, this message translates to:
  /// **'At Least 1 Special Character (!@#\$...)'**
  String get min1SpecialChar;

  /// No description provided for @passMin8Chars.
  ///
  /// In en, this message translates to:
  /// **'Password must have at least 8 characters.'**
  String get passMin8Chars;

  /// No description provided for @passMin1UpperCase.
  ///
  /// In en, this message translates to:
  /// **'Password must have at least 1 uppercase letter.'**
  String get passMin1UpperCase;

  /// No description provided for @passMin1SpecialChar.
  ///
  /// In en, this message translates to:
  /// **'Password must have at least 1 special character.'**
  String get passMin1SpecialChar;

  /// No description provided for @loginLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Logging In…'**
  String get loginLoadingTitle;

  /// No description provided for @loginLoadingDesc.
  ///
  /// In en, this message translates to:
  /// **'Hang on a sec, we’re checking your account.'**
  String get loginLoadingDesc;

  /// No description provided for @loginFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Oops, Couldn\'t Log In'**
  String get loginFailedTitle;

  /// No description provided for @loginFailedDesc.
  ///
  /// In en, this message translates to:
  /// **'Something didn’t go through. Let’s try again.'**
  String get loginFailedDesc;

  /// No description provided for @registerLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Setting Up Your Account…'**
  String get registerLoadingTitle;

  /// No description provided for @registerLoadingDesc.
  ///
  /// In en, this message translates to:
  /// **'Hang tight! We’re getting everything ready for you.'**
  String get registerLoadingDesc;

  /// No description provided for @registerFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Oops, this email is already in use'**
  String get registerFailedTitle;

  /// No description provided for @registerFailedDesc.
  ///
  /// In en, this message translates to:
  /// **'It looks like this email is already registered. Try using a different one, okay?'**
  String get registerFailedDesc;

  /// No description provided for @otpLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking OTP'**
  String get otpLoadingTitle;

  /// No description provided for @otpLoadingDesc.
  ///
  /// In en, this message translates to:
  /// **'Please wait, almost done.'**
  String get otpLoadingDesc;

  /// No description provided for @otpFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'That didn’t work'**
  String get otpFailedTitle;

  /// No description provided for @otpFailedDesc.
  ///
  /// In en, this message translates to:
  /// **'The OTP seems incorrect or has expired.'**
  String get otpFailedDesc;

  /// No description provided for @ktpLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Scanning Your ID…'**
  String get ktpLoadingTitle;

  /// No description provided for @ktpLoadingDesc.
  ///
  /// In en, this message translates to:
  /// **'Hold on a moment! We\'re extracting the details.'**
  String get ktpLoadingDesc;

  /// No description provided for @ktpScanFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'KTP Can\'t Be Read'**
  String get ktpScanFailedTitle;

  /// No description provided for @ktpScanFailedDesc.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t detect any data from your KTP. Please try taking another photo.'**
  String get ktpScanFailedDesc;

  /// No description provided for @ktpTiedTitle.
  ///
  /// In en, this message translates to:
  /// **'KTP Already Used'**
  String get ktpTiedTitle;

  /// No description provided for @ktpTiedDesc.
  ///
  /// In en, this message translates to:
  /// **'It looks like this KTP has been used before. If you think this is a mistake, contact us.'**
  String get ktpTiedDesc;

  /// No description provided for @faceLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking Your Face…'**
  String get faceLoadingTitle;

  /// No description provided for @faceLoadingDesc.
  ///
  /// In en, this message translates to:
  /// **'Hang tight, this’ll be quick.'**
  String get faceLoadingDesc;

  /// No description provided for @faceFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Oops… Face Not Detected'**
  String get faceFailedTitle;

  /// No description provided for @faceFailedDesc.
  ///
  /// In en, this message translates to:
  /// **'Try again and make sure your face is clearly visible.'**
  String get faceFailedDesc;

  /// No description provided for @faceSmile.
  ///
  /// In en, this message translates to:
  /// **'Please smile'**
  String get faceSmile;

  /// No description provided for @faceBlink.
  ///
  /// In en, this message translates to:
  /// **'Please blink'**
  String get faceBlink;

  /// No description provided for @faceLookLeft.
  ///
  /// In en, this message translates to:
  /// **'Please look left'**
  String get faceLookLeft;

  /// No description provided for @faceLookRight.
  ///
  /// In en, this message translates to:
  /// **'Please look right'**
  String get faceLookRight;

  /// No description provided for @faceHoldStill.
  ///
  /// In en, this message translates to:
  /// **'Please look straight and hold still'**
  String get faceHoldStill;

  /// No description provided for @uploadDocumentHin.
  ///
  /// In en, this message translates to:
  /// **'Click here to choose your PDF document'**
  String get uploadDocumentHin;

  /// No description provided for @todayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayLabel;

  /// No description provided for @yesterdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterdayLabel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @signatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Signatures'**
  String get signatureTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @signDocumentLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Applying Your Signature…'**
  String get signDocumentLoadingTitle;

  /// No description provided for @signDocumentLoadingDesc.
  ///
  /// In en, this message translates to:
  /// **'Almost done! Your document is being processed.'**
  String get signDocumentLoadingDesc;

  /// No description provided for @signDocumentFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Failed to Apply Signature'**
  String get signDocumentFailedTitle;

  /// No description provided for @signDocumentFailedDesc.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while processing your document. Please try again.'**
  String get signDocumentFailedDesc;

  /// No description provided for @signDocumentSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Document Signed Successfully'**
  String get signDocumentSuccessTitle;

  /// No description provided for @signDocumentSuccessDesc.
  ///
  /// In en, this message translates to:
  /// **'Your digital signature has been successfully applied.'**
  String get signDocumentSuccessDesc;

  /// No description provided for @signDocumentSuccessButton.
  ///
  /// In en, this message translates to:
  /// **'Yayyy!'**
  String get signDocumentSuccessButton;

  /// No description provided for @submitText.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitText;

  /// No description provided for @retakeText.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retakeText;

  /// No description provided for @cancelText.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelText;

  /// No description provided for @cameraDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Oops, no camera access'**
  String get cameraDeniedTitle;

  /// No description provided for @cameraDeniedDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enable your camera access in your settings to finish verification'**
  String get cameraDeniedDesc;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @clearText.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearText;

  /// No description provided for @qrCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'QR code invalid'**
  String get qrCodeInvalid;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'id': return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
