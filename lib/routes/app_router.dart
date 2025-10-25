import 'package:go_router/go_router.dart';
import 'package:zign/features/auth/login_screen.dart';
import 'package:zign/features/auth/register_screen.dart';
import 'package:zign/features/document/upload_document_screen.dart';
import 'package:zign/features/email/mail_verification_screen.dart';
import 'package:zign/features/kyc/ktp_verify_screen.dart';
import 'package:zign/features/kyc/liveness/face_liveness_verification.dart';
import 'package:zign/features/splash/splash_screen.dart';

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
        builder : (context , state) => MailVerificationScreen()
      ),
      GoRoute(
        name : 'ktpVerify',
        path : '/ktpVerify',
        builder : (context , state) => KtpVerifyScreen()
      ),
      GoRoute(
        name : 'faceLiveness',
        path : '/faceLiveness',
        builder : (context , state) => FaceLivenessVerification()
      ),
      GoRoute(
        name : 'uploadDocument',
        path : '/uploadDocument',
        builder : (context , state) => UploadDocumentScreen()
      )
    ],
  );
}