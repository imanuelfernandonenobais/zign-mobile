import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/network/base_model_interceptor.dart';

@module
abstract class DioModule {
  @lazySingleton
  Dio dio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConstants.BASE_URL,
        connectTimeout: const Duration(seconds: 30),
      ),
    )..interceptors.add(BaseModelInterceptor());
  }
}