import 'package:dio/dio.dart';
import 'package:zign/core/model/base_model.dart';

class BaseModelInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _handleResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response != null && err.response?.data is Map<String, dynamic>) {
      print("BASE RESPONSE DATA : ${err.response?.data}");
      try {
        final baseModel = BaseModel<dynamic>.fromJson(
          err.response!.data,
              (json) => json,
        );
        baseModel.responseCode = err.response!.statusCode;
        err.response!.data = baseModel; // ubah data-nya di error juga
      } catch (_) {}
    }
    handler.next(err);
  }

  void _handleResponse(Response response, ResponseInterceptorHandler handler) {
    try {
      if (response.data is Map<String, dynamic>) {
        print("BASE RESPONSE DATA : ${response.data}");
        final baseModel = BaseModel<dynamic>.fromJson(
          response.data,
              (json) => json,
        );
        baseModel.responseCode = response.statusCode;
        handler.next(response..data = baseModel);
      } else {
        handler.next(response);
      }
    } catch (e, s) {
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          error: e,
          stackTrace: s,
        ),
      );
    }
  }
}
