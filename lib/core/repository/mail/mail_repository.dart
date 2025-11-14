import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/model/base_model.dart';
import 'package:zign/core/model/mail/mail_response_otp.dart';
import 'package:zign/core/network/api_endpoints.dart';
import 'package:zign/core/network/api_helper.dart';

@injectable
@lazySingleton
class MailRepository {
  final Dio dio;
  late final ApiHelper _apiHelper;

  MailRepository(this.dio,
      this._apiHelper);

  Future<BaseModel<MailResponseOtp>> verifyOtp({
    required String email,
    required String otp
  }) async {
    final response = await _apiHelper.post<MailResponseOtp>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.mailVerifyOtp),
      data: {
        'email' : email,
        'otp' : otp
      },
      fromJson: (json) => MailResponseOtp.fromJson(json)
    );
    return response;
  }
}