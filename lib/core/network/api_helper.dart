import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/model/base_model.dart';
import 'package:zign/core/network/api_endpoints.dart';
import 'package:zign/core/utils/secure_storage.dart';

@lazySingleton
class ApiHelper {
  final Dio dio;
  ApiHelper(
    this.dio,
  ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.headers['Accept'] = 'application/json';
          if (options.data is! FormData) {
            options.headers['Content-Type'] = 'application/json';
          }

          final path = options.path;

          if (ApiEndpoint.isNeedAuthToken(path)) {
            final authToken = await SecureStorage().read(AppConstants.ACCESS_TOKEN);
            if (authToken != null && authToken.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $authToken';
            }
          }

          return handler.next(options);
        },
      ),
    );
    const buildMode = String.fromEnvironment('BUILD_MODE', defaultValue: 'debug');
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        logPrint: (obj) {
          print(obj);
        },
      ),
    );
  }

  Future<BaseModel<T>> get<T>(
      String path, {
        Map<String, dynamic>? pathParams,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
        T Function(Map<String, dynamic>)? fromJson,
        T Function(List<dynamic>)? fromList,
      }) async {
    try {
      final resolvedPath = _resolvePathParams(path, pathParams);
      final response = await dio.get(
        resolvedPath,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return _convert<T>(response.data as BaseModel<dynamic>, fromJson: fromJson,fromList: fromList,);
    } on DioException catch (e) {
      final resolvedPath = _resolvePathParams(path, pathParams);
      final response = e.response;
      print("response data : ${response?.data.toString()}");
      return _convert<T>(response?.data as BaseModel<dynamic>, fromJson: fromJson,fromList: fromList,);
    } catch (e) {
      return BaseModel<T>(
        data: null,
        success: false,
        message: e.toString(),
      );
    }
  }

  Future<BaseModel<T>> post<T>(
      String path, {
        Map<String, dynamic>? pathParams,
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
        T Function(Map<String, dynamic>)? fromJson,
        T Function(List<dynamic>)? fromList,
      }) async {
    try {
      final resolvedPath = _resolvePathParams(path, pathParams);
      final response = await dio.post(
        resolvedPath,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );

      return _convert<T>(response.data as BaseModel<dynamic>, fromJson: fromJson);
    } on DioException catch (e) {
      final resolvedPath = _resolvePathParams(path, pathParams);
      final response = e.response;
      print("response data : ${response?.data.toString()}");
      return _convert<T>(response?.data as BaseModel<dynamic>, fromJson: fromJson,fromList: fromList,);
    } catch (e) {
      return BaseModel<T>(
        data: null,
        success: false,
        message: e.toString(),
      );
    }
  }

  Future<BaseModel<T>> put<T>(
      String path, {
        Map<String, dynamic>? pathParams,
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
        T Function(Map<String, dynamic>)? fromJson,
      }) async {
    try {
      final resolvedPath = _resolvePathParams(path, pathParams);
      final response = await dio.put(
        resolvedPath,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );

      return _convert<T>(response.data as BaseModel<dynamic>, fromJson: fromJson);
    } on DioException catch (e) {
      final resolvedPath = _resolvePathParams(path, pathParams);
      final response = e.response;
      print("response data : ${response?.data.toString()}");
      return _convert<T>(response?.data as BaseModel<dynamic>, fromJson: fromJson);
    } catch (e) {
      return BaseModel<T>(
        data: null,
        success: false,
        message: e.toString(),
      );
    }
  }

  Future<BaseModel<T>> delete<T>(
      String path, {
        Map<String, dynamic>? pathParams,
        Map<String, dynamic>? data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
        T Function(Map<String, dynamic>)? fromJson,
      }) async {
    try {
      final resolvedPath = _resolvePathParams(path, pathParams);
      final response = await dio.delete(
        resolvedPath,
        data: data,
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return _convert<T>(response.data as BaseModel<dynamic>, fromJson: fromJson);
    } on DioException catch (e) {
      final resolvedPath = _resolvePathParams(path, pathParams);
      final response = e.response;
      print("response data : ${response?.data.toString()}");
      return _convert<T>(response?.data as BaseModel<dynamic>, fromJson: fromJson);
    } catch (e) {
      return BaseModel<T>(
        data: null,
        success: false,
        message: e.toString(),
      );
    }
  }
  BaseModel<T> _convert<T>(
      BaseModel<dynamic> base, {
        T Function(Map<String, dynamic>)? fromJson,
        T Function(List<dynamic>)? fromList,
      }) {
    final data = base.data;

    if (data == null) {
      return BaseModel<T>(
        data: null,
        success: base.success,
        message: base.message,
        error: base.error,
      );
    }

    if (data is T) {
      return BaseModel<T>(
        data: data,
        success: base.success,
        message: base.message,
        error: base.error,
      );
    }

    if (data is List && fromList != null) {
      try {
        final parsed = fromList(data);
        return BaseModel<T>(
          data: parsed,
          success: base.success,
          message: base.message,
          error: base.error,
        );
      } catch (err, stack) {
        print("Error parsing via fromList: $err");
      }
    }

    if (data is List && fromJson != null) {
      try {
        final list = data.map((e) {
          final parsed = fromJson(Map<String, dynamic>.from(e));
          return parsed;
        }).toList();

        return BaseModel<T>(
          data: list as T,
          success: base.success,
          message: base.message,
          error: base.error,
        );
      } catch (err, stack) {
        print("Error parsing list via fromJson: $err");
      }
    }

    if (data is Map<String, dynamic> && fromJson != null) {
      try {
        final parsed = fromJson(data);
        return BaseModel<T>(
          data: parsed,
          success: base.success,
          message: base.message,
          error: base.error,
        );
      } catch (err, stack) {
        print("Error parsing map via fromJson: $err");
      }
    }

    return BaseModel<T>(
      data: data as T,
      success: base.success,
      message: base.message,
      error: base.error,
    );
  }

  String _resolvePathParams(String path, Map<String, dynamic>? params) {
    if (params == null) return path;
    var resolved = path;
    params.forEach((key, value) {
      resolved = resolved.replaceAll('{$key}', Uri.encodeComponent(value.toString()));
    });
    return resolved;
  }
}
