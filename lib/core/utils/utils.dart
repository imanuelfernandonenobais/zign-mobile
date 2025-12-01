import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zign/common/base/custom_button.dart';
import 'package:zign/common/utils/assets_id.dart';
import 'package:zign/common/utils/font.dart';
import 'package:zign/common/widgets/bottom_sheet_dialog_status.dart';
import 'package:zign/gen/assets.gen.dart';
import 'package:zign/languages/app_localizations.dart';

Future<bool> checkAndRequestStoragePermission() async {
  Permission permissionType = Permission.storage;
  if (Platform.isAndroid) {
    final androidInfo = await DeviceInfoPlugin().androidInfo;

    // Jika Android 13 (SDK 33) ke atas
    if (androidInfo.version.sdkInt >= 33) {
      permissionType = Permission.photos;
    }
  }

  final status = await permissionType.status;

  if (status.isGranted) {
    return true;
  } else if (status.isPermanentlyDenied) {
    return false;
  } else {
    final result = await permissionType.request();

    if (result.isGranted) {
      return true;
    } else if (result.isPermanentlyDenied) {
      return false;
    }
  }
  return false;
}
void showPermissionRejectedSheet(BuildContext context){
  final loc = AppLocalizations.of(context);
  BottomSheetDialogStatus.show(
      context,
      icon : getAssets(Assets.icons.icFile).toSvgPicture(width : 120 , height : 120),
      titleText: Text(
          loc?.storageDeniedTitle ?? "",
          style : AppFont.getFont(scale: AppFontTypeScale.titleLarge),
        textAlign: TextAlign.center,
      ),
      subtitleText: Text(
          loc?.storageDeniedDesc ?? "",
          style : AppFont.getFont(scale: AppFontTypeScale.bodyDefault),
        textAlign: TextAlign.center,
      ),
      primaryButton: CustomButton(
          onPressed: () async {
            await openAppSettings();
          },
          text : loc?.storagePermissionEnable ?? ""
      )
  );
}
