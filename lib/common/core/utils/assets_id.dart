import 'dart:ui';
import 'package:zign/gen/assets.gen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class AssetsId {
  final String? package;
  final String name;

  const AssetsId(this.name, {this.package});

  Image toImage({
    Key? key,
    AssetBundle? bundle,
    double? width,
    double? height,
    BoxFit? fit = BoxFit.cover,
    Alignment alignment = Alignment.center,
    Rect? centerSlice,
    Color? color,
  }) {
    return Image.asset(
      name,
      key: key,
      bundle: bundle,
      package: package,
      width: width,
      height: height,
      fit: fit,
      color: color,
      alignment: alignment,
      centerSlice: centerSlice,
    );
  }

  SvgPicture toSvgPicture({
    Key? key,
    AssetBundle? bundle,
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    Color? color,
  }) {
    return SvgPicture.asset(
      name,
      key: key,
      bundle: bundle,
      package: package,
      width: width,
      height: height,
      fit: fit,
      color: color,
      alignment: alignment,
    );
  }

  AssetImage toAssetImage({AssetBundle? bundle}) {
    return AssetImage(name, package: package, bundle: bundle);
  }
}

/// ✨ Extension supaya FlutterGen bisa di-convert ke AssetsId
extension AssetGenImageX on AssetGenImage {
  AssetsId get id => AssetsId(path);
}

extension StringAssetX on String {
  AssetsId get id => AssetsId(this);
}

AssetsId getAssets(dynamic asset) {
  if (asset is AssetGenImage) return AssetsId(asset.path);
  if (asset is String) return AssetsId(asset);
  throw Exception("Unsupported asset type: ${asset.runtimeType}");
}
