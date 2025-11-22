import 'package:json_annotation/json_annotation.dart';

part 'document_upload_response.g.dart';

@JsonSerializable()
class DocumentUploadResponse {
  final String? id;
  final String? user_id;
  final String? signed_file_id;
  final String? original_file_id;
  final String? cover_url;
  final String? sign_id;
  final String? status;
  final String? metadata;
  final String? created_at;
  final String? updated_at;
  final String? deleted_at;
  DocumentUploadResponse({
    this.id,
    this.user_id,
    this.signed_file_id,
    this.original_file_id,
    this.cover_url,
    this.sign_id,
    this.status,
    this.metadata,
    this.created_at,
    this.updated_at,
    this.deleted_at
  });
  factory DocumentUploadResponse.fromJson(Map<String , dynamic> json) => _$DocumentUploadResponseFromJson(json);
  Map<String , dynamic> toJson() => _$DocumentUploadResponseToJson(this);
}