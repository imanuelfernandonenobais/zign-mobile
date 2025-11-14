// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mail_response_otp.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MailResponseOtp _$MailResponseOtpFromJson(Map<String, dynamic> json) =>
    MailResponseOtp(
      token: json['token'] as String?,
      expires_in: (json['expires_in'] as num?)?.toInt(),
    );

Map<String, dynamic> _$MailResponseOtpToJson(MailResponseOtp instance) =>
    <String, dynamic>{
      'token': instance.token,
      'expires_in': instance.expires_in,
    };
