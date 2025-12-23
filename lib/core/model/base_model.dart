import 'package:json_annotation/json_annotation.dart';
import 'error_code.dart'; // Pastikan import ini ada

part 'base_model.g.dart'; // Sesuaikan nama file ini

Object? _readSuccess(Map json, String key) {
  return json['success'] ?? json['is_success'];
}

// 1. CLASS UTAMA (WRAPPER)
@JsonSerializable(genericArgumentFactories: true)
class BaseModel<T> {
  final T? data; // Data bisa berupa Object biasa atau BasePaginateData
  @JsonKey(readValue: _readSuccess)
  final bool? success;
  final String? message;
  int? responseCode;
  final ErrorCode? error;

  BaseModel({
    this.data,
    this.success,
    this.message,
    this.responseCode,
    this.error,
  });

  factory BaseModel.fromJson(
      Map<String, dynamic> json,
      T Function(Object? json) fromJsonT,
      ) =>
      _$BaseModelFromJson(json, fromJsonT);

  // PERBAIKAN: Tambahkan tanda tanya (?) pada Object
  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$BaseModelToJson(this, toJsonT);
}

// 2. STRUKTUR PAGINASI
@JsonSerializable(genericArgumentFactories: true)
class BasePaginateData<T> {
  final int? count_total_size;
  final int? count_total_page;
  final int? count_total;
  final int? previous_page;
  final int? next_page;

  @JsonKey(name: "rows_data")
  final RowsData<T>? rowsData;

  BasePaginateData({
    this.count_total_size,
    this.count_total_page,
    this.count_total,
    this.previous_page,
    this.next_page,
    this.rowsData,
  });

  factory BasePaginateData.fromJson(
      Map<String, dynamic> json,
      T Function(Object? json) fromJsonT,
      ) =>
      _$BasePaginateDataFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$BasePaginateDataToJson(this, toJsonT);
}

// 3. DATA LIST (ISI PAGINASI)
@JsonSerializable(genericArgumentFactories: true)
class RowsData<T> {
  final List<T>? docs;

  RowsData({this.docs});

  factory RowsData.fromJson(
      Map<String, dynamic> json,
      T Function(Object? json) fromJsonT,
      ) =>
      _$RowsDataFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      _$RowsDataToJson(this, toJsonT);
}