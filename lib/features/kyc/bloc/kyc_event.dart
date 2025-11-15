import 'package:zign/core/base/base_event.dart';

class KycEvent extends BaseEvent {}

class KycKtpVerifyEvent extends KycEvent {
  final String croppedKtpImage;
  final String croppedFaceImage;
  KycKtpVerifyEvent({required this.croppedKtpImage , required this.croppedFaceImage});
}

class KycFaceVerifyEvent extends KycEvent {
  final String croppedFaceImage;
  KycFaceVerifyEvent({required this.croppedFaceImage});
}