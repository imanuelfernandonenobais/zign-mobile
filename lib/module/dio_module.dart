import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@module
abstract class DioModule {
  @lazySingleton
  Dio dio() {
    return Dio(
      BaseOptions(
        baseUrl: "https://api.atomepay.net",
        connectTimeout: const Duration(seconds: 30),
      ),
    );//..interceptors.add(BaseModelInterceptor());
  }
}