import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/model/base_model.dart';
import 'package:zign/core/model/document/document.dart';
import 'package:zign/core/model/document/document_upload_response.dart';
import 'package:zign/core/model/signature/signature.dart';
import 'package:zign/core/network/api_endpoints.dart';
import 'package:zign/core/network/api_helper.dart';

@injectable
@lazySingleton
class SignatureRepository {
  final Dio dio;
  late final ApiHelper _apiHelper;

  SignatureRepository(this.dio,
      this._apiHelper);

  Future<BaseModel<BasePaginateData<Signature>>> fetchSignatures({required int page , required int limit}) async {
    final response = await _apiHelper.get<BasePaginateData<Signature>>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.signatureList),
      queryParameters: {
        'page' : page,
        'limit' : limit
      },
      fromJson: (json) => BasePaginateData.fromJson(
        json,
            (jsonItem) => Signature.fromJson(jsonItem as Map<String, dynamic>),
      ),
    );
    return response;
  }

  Future<BaseModel<DocumentUploadResponse>> uploadSignature({required dynamic data}) async {
    final response = await _apiHelper.post<DocumentUploadResponse>(
        ApiEndpoint.getApiEndpoint(ApiEndpoints.signatureUpload),
        data : data,
        fromJson: (json) => DocumentUploadResponse.fromJson(json)
    );
    return response;
  }
}