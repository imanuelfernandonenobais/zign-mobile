// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Document _$DocumentFromJson(Map<String, dynamic> json) => Document(
      id: json['id'] as String?,
      original_file_id: json['original_file_id'] as String?,
      signed_file_id: json['signed_file_id'] as String?,
      user_id: json['user_id'] as String?,
      cover_url: json['cover_url'] as String?,
      status: json['status'] as String?,
      created_at: json['created_at'] as String?,
    );

Map<String, dynamic> _$DocumentToJson(Document instance) => <String, dynamic>{
      'id': instance.id,
      'original_file_id': instance.original_file_id,
      'signed_file_id': instance.signed_file_id,
      'user_id': instance.user_id,
      'cover_url': instance.cover_url,
      'status': instance.status,
      'created_at': instance.created_at,
    };
