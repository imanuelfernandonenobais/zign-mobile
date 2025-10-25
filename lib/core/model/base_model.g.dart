// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BaseModel<T> _$BaseModelFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    BaseModel<T>(
      data: _$nullableGenericFromJson(json['data'], fromJsonT),
      success: json['success'] as bool?,
      message: json['message'] as String?,
      responseCode: (json['responseCode'] as num?)?.toInt(),
      error: json['error'] == null ? null : ErrorCode.fromJson(json['error']),
    );

Map<String, dynamic> _$BaseModelToJson<T>(
  BaseModel<T> instance,
  Object? Function(T value) toJsonT,
) =>
    <String, dynamic>{
      'data': _$nullableGenericToJson(instance.data, toJsonT),
      'success': instance.success,
      'message': instance.message,
      'responseCode': instance.responseCode,
      'error': instance.error,
    };

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) =>
    input == null ? null : fromJson(input);

Object? _$nullableGenericToJson<T>(
  T? input,
  Object? Function(T value) toJson,
) =>
    input == null ? null : toJson(input);

ErrorCode _$ErrorCodeFromJson(Map<String, dynamic> json) => ErrorCode(
      code: (json['code'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ErrorCodeToJson(ErrorCode instance) => <String, dynamic>{
      'code': instance.code,
    };
