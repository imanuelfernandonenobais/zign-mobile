import 'package:json_annotation/json_annotation.dart';

part 'sign_document_response.g.dart';

@JsonSerializable()
class SignDocumentResponse {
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
  SignDocumentResponse({this.id , this.user_id , this.signed_file_id , this.original_file_id ,
  this.cover_url , this.sign_id , this.status , this.metadata , this.created_at , this.updated_at , this.deleted_at});
  factory SignDocumentResponse.fromJson(Map<String , dynamic> json) => _$SignDocumentResponseFromJson(json);
  Map<String , dynamic> toJson() => _$SignDocumentResponseToJson(this);
}