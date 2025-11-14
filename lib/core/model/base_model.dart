import 'package:json_annotation/json_annotation.dart';

part 'base_model.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class BaseModel<T> {
  final T? data;
  final bool? success;
  final String? message;
  int? responseCode;
  final ErrorCode? error;

  BaseModel({this.data, this.success , this.message , this.responseCode , this.error});

  factory BaseModel.fromJson(
      Map<String, dynamic> json, T Function(Object? json) fromJsonT) =>
      _$BaseModelFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$BaseModelToJson(this, toJsonT);
}
@JsonSerializable()
class ErrorCode {
  final String? code;
  ErrorCode({this.code});
  factory ErrorCode.fromJson(dynamic json) {
    return _$ErrorCodeFromJson(json);
  }
  Map<String , dynamic> toJson() => _$ErrorCodeToJson(this);
}