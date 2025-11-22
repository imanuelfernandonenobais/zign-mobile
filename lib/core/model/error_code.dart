import 'package:json_annotation/json_annotation.dart';

part 'error_code.g.dart';

@JsonSerializable()
class ErrorCode {
  final String? code;
  ErrorCode({this.code});
  factory ErrorCode.fromJson(dynamic json) {
    return _$ErrorCodeFromJson(json);
  }
  Map<String , dynamic> toJson() => _$ErrorCodeToJson(this);
}