import 'package:json_annotation/json_annotation.dart';

part 'signature.g.dart';

@JsonSerializable()
class Signature {
  final String? id;
  final String? user_id;
  final String? preview_url;
  final String? created_at;
  Signature({this.id , this.user_id , this.preview_url , this.created_at});
  factory Signature.fromJson(Map<String , dynamic> json) => _$SignatureFromJson(json);
  Map<String , dynamic> toJson() => _$SignatureToJson(this);
}