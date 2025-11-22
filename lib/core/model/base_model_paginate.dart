// import 'package:json_annotation/json_annotation.dart';
// import 'error_code.dart';
//
// part 'base_model_paginate.g.dart';
//
// @JsonSerializable(genericArgumentFactories: true)
// class BaseModelPaginate<T> {
//   final BasePaginateData<T>? data;
//   final bool? success;
//   final String? message;
//   final int? responseCode;
//   final ErrorCode? error;
//
//   BaseModelPaginate({
//     this.data,
//     this.success,
//     this.message,
//     this.responseCode,
//     this.error,
//   });
//
//   factory BaseModelPaginate.fromJson(
//       Map<String, dynamic> json,
//       T Function(Object? json) fromJsonT,
//       ) =>
//       _$BaseModelPaginateFromJson(json, fromJsonT);
//
//   Map<String, dynamic> toJson(
//       Object? Function(T value) toJsonT,
//       ) =>
//       _$BaseModelPaginateToJson(this, toJsonT);
// }
//
// @JsonSerializable(genericArgumentFactories: true)
// class BasePaginateData<T> {
//   final int? count_total_size;
//   final int? count_total_page;
//   final int? count_total;
//   final int? previous_page;
//   final int? next_page;
//
//   @JsonKey(name: "rows_data")
//   final RowsData<T>? rowsData;
//
//   BasePaginateData({
//     this.count_total_size,
//     this.count_total_page,
//     this.count_total,
//     this.previous_page,
//     this.next_page,
//     this.rowsData,
//   });
//
//   factory BasePaginateData.fromJson(
//       Map<String, dynamic> json,
//       T Function(Object? json) fromJsonT,
//       ) =>
//       _$BasePaginateDataFromJson(json, fromJsonT);
//
//   Map<String, dynamic> toJson(
//       Object? Function(T value) toJsonT,
//       ) =>
//       _$BasePaginateDataToJson(this, toJsonT);
// }
//
// @JsonSerializable(genericArgumentFactories: true)
// class RowsData<T> {
//   final List<T>? docs;
//
//   RowsData({this.docs});
//
//   factory RowsData.fromJson(
//       Map<String, dynamic> json,
//       T Function(Object? json) fromJsonT,
//       ) =>
//       _$RowsDataFromJson(json, fromJsonT);
//
//   // PERBAIKAN: Gunakan 'Object?' bukan 'Object'
//   Map<String, dynamic> toJson(
//       Object? Function(T value) toJsonT,
//       ) =>
//       _$RowsDataToJson(this, toJsonT);
// }