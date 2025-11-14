import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/network/base_model_interceptor.dart';

@module
abstract class DioModule {
  @lazySingleton
  Dio dio() {
    return Dio(
      BaseOptions(
        baseUrl: "https://api.titikkoma.space",
        connectTimeout: const Duration(seconds: 30),
      ),
    )..interceptors.add(BaseModelInterceptor());
  }
}