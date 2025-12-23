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
      success: _readSuccess(json, 'success') as bool?,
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

BasePaginateData<T> _$BasePaginateDataFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    BasePaginateData<T>(
      count_total_size: (json['count_total_size'] as num?)?.toInt(),
      count_total_page: (json['count_total_page'] as num?)?.toInt(),
      count_total: (json['count_total'] as num?)?.toInt(),
      previous_page: (json['previous_page'] as num?)?.toInt(),
      next_page: (json['next_page'] as num?)?.toInt(),
      rowsData: json['rows_data'] == null
          ? null
          : RowsData<T>.fromJson(json['rows_data'] as Map<String, dynamic>,
              (value) => fromJsonT(value)),
    );

Map<String, dynamic> _$BasePaginateDataToJson<T>(
  BasePaginateData<T> instance,
  Object? Function(T value) toJsonT,
) =>
    <String, dynamic>{
      'count_total_size': instance.count_total_size,
      'count_total_page': instance.count_total_page,
      'count_total': instance.count_total,
      'previous_page': instance.previous_page,
      'next_page': instance.next_page,
      'rows_data': instance.rowsData?.toJson(
        (value) => toJsonT(value),
      ),
    };

RowsData<T> _$RowsDataFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) =>
    RowsData<T>(
      docs: (json['docs'] as List<dynamic>?)?.map(fromJsonT).toList(),
    );

Map<String, dynamic> _$RowsDataToJson<T>(
  RowsData<T> instance,
  Object? Function(T value) toJsonT,
) =>
    <String, dynamic>{
      'docs': instance.docs?.map(toJsonT).toList(),
    };
