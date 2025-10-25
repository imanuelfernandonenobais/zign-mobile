import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zign/common/core/utils/assets_id.dart';
import 'package:zign/common/core/utils/font.dart';
import 'package:zign/common/core/utils/utils.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/languages/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Scaffold(
        body: Container(
            child : Stack(
              children: [
                Center(
                    child : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        getAssets(Assets.icons.zignLogo).toSvgPicture(width : 120 , height : 120)
                      ],
                    )
                ),
                Positioned(
                  bottom : MediaQuery.of(context).viewPadding.bottom + 16,
                  left : 0,
                  right : 0,
                  child : Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(loc?.zignTagLine ?? "" , style : AppFont.getFont(scale: AppFontTypeScale.bodyDefaultMedium))
                    ],
                  )
                )
              ],
            )
        )
    );
  }

  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isDenied || status.isPermanentlyDenied) {
      final result = await Permission.notification.request();
    }
  }

  Future<void> _init() async {
    await _requestNotificationPermission();
    Timer(const Duration(seconds: 2), () async {
      if (mounted) {
        clearStackAndNavigate(context, 'login');
        // if (await utils.isLoggedIn()) {
        //   utils.clearStackAndNavigate(context, "mainScreen");
        // } else {
        //   utils.clearStackAndNavigate(context, "login");
        // }
      }
    });
  }
}