import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/model/base_model.dart';
import 'package:zign/core/network/api_endpoints.dart';
import 'package:zign/core/network/api_helper.dart';

@injectable
@lazySingleton
class KycRepository {
  final Dio dio;
  late final ApiHelper _apiHelper;

  KycRepository(this.dio,
      this._apiHelper);

  Future<BaseModel<String>> verifyKtp({
    required dynamic data
  }) async {
    final response = await _apiHelper.post<String>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.verificationOcr),
      data : data,
      fromJson: (json) => json as String
    );
    return response;
  }
  Future<BaseModel<String>> verifyFace({
    required dynamic data
  }) async {
    final response = await _apiHelper.post<String>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.verificationFace),
      data : data,
      fromJson: (json) => json as String
    );
    return response;
  }
}