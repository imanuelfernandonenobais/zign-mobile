import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

class DeeplinkHandler {
  static void handleDeeplink(String deeplink, BuildContext context) {
    final uri = Uri.parse(deeplink);
    if (uri.scheme == 'zign') {
      switch (uri.host) {
        case 'mobile-verify':
          final userId = uri.queryParameters['user_id'];
          if (userId != null && userId.isNotEmpty) {
            context.go('/mobileVerify', extra: {'userId': userId});
          }
          break;
        default:
          context.go('/');
      }
    }
  }
}

