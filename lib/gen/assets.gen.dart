/// GENERATED CODE - DO NOT MODIFY BY HAND
/// *****************************************************
///  FlutterGen
/// *****************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: directives_ordering,unnecessary_import,implicit_dynamic_list_literal,deprecated_member_use

import 'package:flutter/widgets.dart';

class $AssetsIconsGen {
  const $AssetsIconsGen();

  /// File path: assets/icons/arrow_back_icon_black.svg
  String get arrowBackIconBlack => 'assets/icons/arrow_back_icon_black.svg';

  /// File path: assets/icons/ic_camera.svg
  String get icCamera => 'assets/icons/ic_camera.svg';

  /// File path: assets/icons/ic_document.svg
  String get icDocument => 'assets/icons/ic_document.svg';

  /// File path: assets/icons/ic_document_add.svg
  String get icDocumentAdd => 'assets/icons/ic_document_add.svg';

  /// File path: assets/icons/ic_failed.svg
  String get icFailed => 'assets/icons/ic_failed.svg';

  /// File path: assets/icons/ic_file.svg
  String get icFile => 'assets/icons/ic_file.svg';

  /// File path: assets/icons/ic_hourglass.svg
  String get icHourglass => 'assets/icons/ic_hourglass.svg';

  /// File path: assets/icons/ic_ktp_find.svg
  String get icKtpFind => 'assets/icons/ic_ktp_find.svg';

  /// File path: assets/icons/ic_mail_taken.svg
  String get icMailTaken => 'assets/icons/ic_mail_taken.svg';

  /// File path: assets/icons/ic_profile.svg
  String get icProfile => 'assets/icons/ic_profile.svg';

  /// File path: assets/icons/ic_sign.svg
  String get icSign => 'assets/icons/ic_sign.svg';

  /// File path: assets/icons/ic_signature.svg
  String get icSignature => 'assets/icons/ic_signature.svg';

  /// File path: assets/icons/ic_signature_2.svg
  String get icSignature2 => 'assets/icons/ic_signature_2.svg';

  /// File path: assets/icons/ic_success.svg
  String get icSuccess => 'assets/icons/ic_success.svg';

  /// File path: assets/icons/identity_card.svg
  String get identityCard => 'assets/icons/identity_card.svg';

  /// File path: assets/icons/user_verification.svg
  String get userVerification => 'assets/icons/user_verification.svg';

  /// List of all assets
  List<String> get values => [
        arrowBackIconBlack,
        icCamera,
        icDocument,
        icDocumentAdd,
        icFailed,
        icFile,
        icHourglass,
        icKtpFind,
        icMailTaken,
        icProfile,
        icSign,
        icSignature,
        icSignature2,
        icSuccess,
        identityCard,
        userVerification
      ];
}

class $AssetsImagesGen {
  const $AssetsImagesGen();

  /// File path: assets/images/zignLogo.png
  AssetGenImage get zignLogo =>
      const AssetGenImage('assets/images/zignLogo.png');

  /// List of all assets
  List<AssetGenImage> get values => [zignLogo];
}

class Assets {
  Assets._();

  static const $AssetsIconsGen icons = $AssetsIconsGen();
  static const $AssetsImagesGen images = $AssetsImagesGen();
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
