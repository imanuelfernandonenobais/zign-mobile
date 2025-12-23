// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_user_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileUserResponse _$ProfileUserResponseFromJson(Map<String, dynamic> json) =>
    ProfileUserResponse(
      id: json['id'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      is_email_verified: json['is_email_verified'] as bool?,
      is_verified: json['is_verified'] as bool?,
      is_face_recognized: json['is_face_recognized'] as bool?,
      profile_picture: json['profile_picture'] as String?,
    );

Map<String, dynamic> _$ProfileUserResponseToJson(
        ProfileUserResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'is_email_verified': instance.is_email_verified,
      'is_verified': instance.is_verified,
      'is_face_recognized': instance.is_face_recognized,
      'profile_picture': instance.profile_picture,
    };
