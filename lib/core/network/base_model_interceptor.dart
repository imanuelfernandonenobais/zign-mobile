import 'package:dio/dio.dart';
// Sesuaikan path import ini
import 'package:zign/core/model/base_model.dart';

class BaseModelInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _handleResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Cek apakah ada response dan datanya berupa Map (JSON valid)
    if (err.response != null && err.response?.data is Map<String, dynamic>) {
      print("BASE RESPONSE ERROR DATA : ${err.response?.data}");
      try {
        // PERBAIKAN: Tambahkan (json) => json sebagai parameter kedua
        final baseModel = BaseModel<dynamic>.fromJson(
          err.response!.data,
              (json) => json,
        );

        baseModel.responseCode = err.response!.statusCode;
        err.response!.data = baseModel; // Replace data error dengan BaseModel
      } catch (e) {
        print("Gagal parsing error ke BaseModel: $e");
      }
    }
    handler.next(err);
  }

  void _handleResponse(Response response, ResponseInterceptorHandler handler) {
    try {
      if (response.data is Map<String, dynamic>) {
        // print("BASE RESPONSE SUCCESS DATA : ${response.data}"); // Optional debug

        // PERBAIKAN: Tambahkan (json) => json sebagai parameter kedua
        final baseModel = BaseModel<dynamic>.fromJson(
          response.data,
              (json) => json,
        );

        baseModel.responseCode = response.statusCode;

        // Teruskan response yang datanya sudah diubah menjadi object BaseModel
        handler.next(response..data = baseModel);
      } else {
        // Jika bukan JSON (misal download file), teruskan apa adanya
        handler.next(response);
      }
    } catch (e, s) {
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          error: e,
          stackTrace: s,
          type: DioExceptionType.unknown, // Best practice menambahkan type
        ),
      );
    }
  }
}