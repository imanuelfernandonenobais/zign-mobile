import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:zign/routes/app_router.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';

import 'injection.dart';
import 'languages/app_localizations.dart';
import 'languages/bloc/language_bloc.dart';
import 'languages/bloc/language_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //await requestCameraPermission();
  await configureDependencies();
  await getIt.allReady();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp
  ]);

  runApp(
      BlocProvider(
          create : (_) => LanguageBloc(),
          child : const MyApp()
      )
  );
}

// /// Requests camera permission from the user.
// Future<void> requestCameraPermission() async {
//   final status = await Permission.camera.request();
//   if (!status.isGranted) {
//     // Handle permission denial
//     runApp(const PermissionDeniedApp());
//   }
// }
//
// class PermissionDeniedApp extends StatelessWidget {
//   const PermissionDeniedApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//         appBar: AppBar(
//           title: const Text("Permission Denied"),
//         ),
//         body: Center(
//           child: AlertDialog(
//             title: const Text("Permission Denied"),
//             content: const Text("Camera access is required for verification."),
//             actions: [
//               TextButton(
//                 onPressed: () => SystemNavigator.pop(),
//                 child: const Text("OK"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late StreamSubscription _deepLinkSubscription;
  final _appLinks = AppLinks();

  @override
  void initState() {
    super.initState();
    _initDeepLinkListener();
  }

  @override
  void dispose() {
    _deepLinkSubscription.cancel();
    super.dispose();
  }

  void _initDeepLinkListener() {
    _deepLinkSubscription = _appLinks.uriLinkStream.listen(
      (Uri uri) {
        _handleDeepLink(uri);
      },
      onError: (err) {
        // Handle error
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    if (uri.scheme == 'zign') {
      switch (uri.host) {
        case 'mobile-verify':
          final userId = uri.queryParameters['user_id'];
          if (userId != null && userId.isNotEmpty) {
            AppRouter.router.go(
              '/mobileVerify',
              extra: {'userId': userId},
            );
          }
          break;
        default:
          AppRouter.router.go('/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageBloc , LanguageState>(
        builder : (context , state){
          return MaterialApp.router(
            routerConfig: AppRouter.router,
            theme: ThemeData(
              brightness: Brightness.light,
              primarySwatch: Colors.blue,
              visualDensity: VisualDensity.adaptivePlatformDensity,
              fontFamily: 'Roboto',
            ),
            themeMode: ThemeMode.light,
            locale: state.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('id'),
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            localeResolutionCallback: (deviceLocale, supportedLocales) {
              for (var locale in supportedLocales) {
                if (locale.languageCode == deviceLocale?.languageCode) {
                  Intl.defaultLocale = deviceLocale!.toLanguageTag();
                  return deviceLocale;
                }
              }
              Intl.defaultLocale = supportedLocales.first.toLanguageTag();
              return supportedLocales.first;
            },
            debugShowCheckedModeBanner: false,
          );
        }
    );
  }
}