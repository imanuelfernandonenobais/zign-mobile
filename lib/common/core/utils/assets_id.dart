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

class AssetGenImage {
  const AssetGenImage(
      this._assetName, {
        this.size,
        this.flavors = const {},
      });

  final String _assetName;

  final Size? size;
  final Set<String> flavors;

  Image image({
    Key? key,
    AssetBundle? bundle,
    ImageFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? scale,
    double? width,
    double? height,
    Color? color,
    Animation<double>? opacity,
    BlendMode? colorBlendMode,
    BoxFit? fit,
    AlignmentGeometry alignment = Alignment.center,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    bool gaplessPlayback = false,
    bool isAntiAlias = false,
    String? package,
    FilterQuality filterQuality = FilterQuality.low,
    int? cacheWidth,
    int? cacheHeight,
  }) {
    return Image.asset(
      _assetName,
      key: key,
      bundle: bundle,
      frameBuilder: frameBuilder,
      errorBuilder: errorBuilder,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      scale: scale,
      width: width,
      height: height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      isAntiAlias: isAntiAlias,
      package: package,
      filterQuality: filterQuality,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
    );
  }

  ImageProvider provider({
    AssetBundle? bundle,
    String? package,
  }) {
    return AssetImage(
      _assetName,
      bundle: bundle,
      package: package,
    );
  }

  String get path => _assetName;

  String get keyName => _assetName;
}
