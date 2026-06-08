import 'package:go_router/go_router.dart';
import 'package:zign/features/document/sign_document_screen.dart';
import 'package:zign/features/kyc/liveness/face_liveness_page.dart';
import 'package:zign/features/auth/login_screen.dart';
import 'package:zign/features/auth/register_screen.dart';
import 'package:zign/features/document/upload_document_screen.dart';
import 'package:zign/features/email/mail_verification_screen.dart';
import 'package:zign/features/kyc/ktp_verify_screen.dart';
import 'package:zign/features/main/main_screen.dart';
import 'package:zign/features/main/signature/choose_signature_screen.dart';
import 'package:zign/features/signature/upload_signature_screen.dart';
import 'package:zign/features/splash/splash_screen.dart';
import 'package:zign/features/mobile_verify/mobile_verify_screen.dart';
import 'package:zign/features/qr_scanner/qr_scanner_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/', // default route
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => SplashScreen(),
      ),
      GoRoute(
        name : 'login',
        path : '/login',
        builder: (context , state) => LoginScreen()
      ),
      GoRoute(
        name: 'register',
        path: '/register',
        builder: (context, state) => RegisterScreen()
      ),
      GoRoute(
        name : 'mailVerification',
        path : '/mailVerification',
        builder : (context , state){
          final verificationType = state.extra as VerificationType;
          return MailVerificationScreen(verificationType: verificationType,);
        }
      ),
      GoRoute(
        name : 'ktpVerify',
        path : '/ktpVerify',
        builder : (context , state) => KtpVerifyScreen()
      ),
      GoRoute(
        name : 'faceVerification',
        path : '/faceVerification',
        builder : (context , state) => FaceLivenessPage()
      ),
      GoRoute(
        name : 'uploadDocument',
        path : '/uploadDocument',
        builder : (context , state) => UploadDocumentScreen()
      ),
      GoRoute(
        name : 'uploadSignature',
        path : '/uploadSignature',
        builder : (context , state) => UploadSignatureScreen()
      ),
      GoRoute(
        name : 'signDocumentScreen',
        path : '/signDocumentScreen',
        builder : (context , state){
          final extra = state.extra as SignInitData;
          return SignDocumentScreen(signInitData: extra);
        }
      ),
      GoRoute(
        name : 'chooseSignatureScreen',
        path : '/chooseSignatureScreen',
        builder : (context , state){
          return ChooseSignatureScreen();
        }
      ),
       GoRoute(
         name : 'mainScreen',
         path : '/mainScreen',
         builder : (context , state) {
           if(state.extra != null) {
             return MainScreen(isKycCompleted: state.extra as bool,);
           } else {
             return MainScreen();
           }
         }
       ),
       GoRoute(
         name: 'mobileVerify',
         path: '/mobileVerify',
         builder: (context, state) {
           final extra = state.extra as Map<String, dynamic>?;
           final userId = extra?['userId'] as String? ?? 'unknown';
           return MobileVerifyScreen(userId: userId);
         }
       ),
       GoRoute(
         name: 'qrScanner',
         path: '/qrScanner',
         builder: (context, state) => const QrScannerScreen(),
       ),
     ],
   );
 }
