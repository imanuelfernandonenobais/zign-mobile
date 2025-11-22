import 'package:json_annotation/json_annotation.dart';

part 'document.g.dart';

@JsonSerializable()
class Document {
  final String? id;
  final String? original_file_id;
  final String? signed_file_id;
  final String? user_id;
  final String? cover_url;
  final String? status;
  final String? created_at;
  Document({this.id , this.original_file_id , this.signed_file_id , this.user_id , this.cover_url , this.status , this.created_at});
  factory Document.fromJson(Map<String , dynamic> json) => _$DocumentFromJson(json);
  Map<String , dynamic> toJson() => _$DocumentToJson(this);
}