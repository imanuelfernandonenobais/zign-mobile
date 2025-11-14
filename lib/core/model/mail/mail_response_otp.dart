import 'package:json_annotation/json_annotation.dart';

part 'mail_response_otp.g.dart';

@JsonSerializable()
class MailResponseOtp {
  final String? token;
  final int? expires_in;
  MailResponseOtp({this.token , this.expires_in});
  factory MailResponseOtp.fromJson(Map<String , dynamic> json) => _$MailResponseOtpFromJson(json);
  Map<String , dynamic> toJson() => _$MailResponseOtpToJson(this);
}