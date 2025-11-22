// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_upload_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DocumentUploadResponse _$DocumentUploadResponseFromJson(
        Map<String, dynamic> json) =>
    DocumentUploadResponse(
      id: json['id'] as String?,
      user_id: json['user_id'] as String?,
      signed_file_id: json['signed_file_id'] as String?,
      original_file_id: json['original_file_id'] as String?,
      cover_url: json['cover_url'] as String?,
      sign_id: json['sign_id'] as String?,
      status: json['status'] as String?,
      metadata: json['metadata'] as String?,
      created_at: json['created_at'] as String?,
      updated_at: json['updated_at'] as String?,
      deleted_at: json['deleted_at'] as String?,
    );

Map<String, dynamic> _$DocumentUploadResponseToJson(
        DocumentUploadResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.user_id,
      'signed_file_id': instance.signed_file_id,
      'original_file_id': instance.original_file_id,
      'cover_url': instance.cover_url,
      'sign_id': instance.sign_id,
      'status': instance.status,
      'metadata': instance.metadata,
      'created_at': instance.created_at,
      'updated_at': instance.updated_at,
      'deleted_at': instance.deleted_at,
    };
