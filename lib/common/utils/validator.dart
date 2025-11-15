import 'package:flutter/material.dart';
import 'package:zign/languages/app_localizations.dart';

enum ValidatorType {
  email
}

class Validator {
  static bool validate(BuildContext context, String text, ValidatorType type, {Function(String?)? errorCallback, Function? successCallback}) {
    final loc = AppLocalizations.of(context);
    switch (type) {
      case ValidatorType.email:
        final regex = RegExp(r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,253}[a-zA-Z0-9])?)+$");
        if (regex.hasMatch(text)) {
          successCallback?.call();
          return true;
        }
        break;
    }

    return false;
  }
}