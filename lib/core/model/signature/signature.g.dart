// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signature.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Signature _$SignatureFromJson(Map<String, dynamic> json) => Signature(
      id: json['id'] as String?,
      user_id: json['user_id'] as String?,
      preview_url: json['preview_url'] as String?,
      created_at: json['created_at'] as String?,
    );

Map<String, dynamic> _$SignatureToJson(Signature instance) => <String, dynamic>{
      'id': instance.id,
      'user_id': instance.user_id,
      'preview_url': instance.preview_url,
      'created_at': instance.created_at,
    };
