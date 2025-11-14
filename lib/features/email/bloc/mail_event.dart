import 'package:zign/core/base/base_event.dart';

class MailEvent extends BaseEvent {}

class MailVerifyOtpEvent extends MailEvent {
  final String email;
  final String otp;
  MailVerifyOtpEvent({required this.email , required this.otp});
}
