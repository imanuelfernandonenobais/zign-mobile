import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/model/base_model.dart';
import 'package:zign/core/network/api_endpoints.dart';
import 'package:zign/core/network/api_helper.dart';

@injectable
@lazySingleton
class AuthRepository {
  final Dio dio;
  late final ApiHelper _apiHelper;

  AuthRepository(this.dio,
      this._apiHelper);

  Future<BaseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiHelper.post<String>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.login),
      data : {
        'email' : email,
        'password' : password
      },
      fromJson: (json) => json as String
    );
    return response;
  }

  Future<BaseModel> register({
    required String email,
    required String password,
    required String confirm_password,
    required String name
  }) async {
    final response = await _apiHelper.post<String>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.register),
      data: {
        'email' : email,
        'password' : password,
        'confirm_password' : confirm_password,
        'name' : name
      },
      fromJson: (json) => json as String
    );
    return response;
  }
}