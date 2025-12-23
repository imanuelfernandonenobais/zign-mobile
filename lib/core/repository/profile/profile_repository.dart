import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/model/base_model.dart';
import 'package:zign/core/model/profile/profile_user_response.dart';
import 'package:zign/core/network/api_endpoints.dart';
import 'package:zign/core/network/api_helper.dart';

@injectable
@lazySingleton
class ProfileRepository {
  final Dio dio;
  late final ApiHelper _apiHelper;

  ProfileRepository(this.dio,
      this._apiHelper);

  Future<BaseModel<ProfileUserResponse>> fetchUserProfile() async {
    final response = await _apiHelper.get<ProfileUserResponse>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.userProfile),
      fromJson: (json) => ProfileUserResponse.fromJson(json)
    );
    return response;
  }
}