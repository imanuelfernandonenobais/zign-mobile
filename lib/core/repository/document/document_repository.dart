import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/model/base_model.dart';
import 'package:zign/core/model/document/document.dart';
import 'package:zign/core/model/document/document_upload_response.dart';
import 'package:zign/core/model/document/sign_document_response.dart';
import 'package:zign/core/network/api_endpoints.dart';
import 'package:zign/core/network/api_helper.dart';

@injectable
@lazySingleton
class DocumentRepository {
  final Dio dio;
  late final ApiHelper _apiHelper;

  DocumentRepository(this.dio,
      this._apiHelper);

  Future<BaseModel<BasePaginateData<Document>>> fetchDocuments({required int page , required int limit}) async {
    final response = await _apiHelper.get<BasePaginateData<Document>>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.documentList),
      queryParameters: {
        'page' : page,
        'limit' : limit
      },
      fromJson: (json) => BasePaginateData.fromJson(
        json,
            (jsonItem) => Document.fromJson(jsonItem as Map<String, dynamic>),
      ),
    );
    return response;
  }

  Future<BaseModel<DocumentUploadResponse>> uploadDocument({required dynamic data}) async {
    final response = await _apiHelper.post<DocumentUploadResponse>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.documentUpload),
      data : data,
      fromJson: (json) => DocumentUploadResponse.fromJson(json)
    );
    return response;
  }

  Future<BaseModel<SignDocumentResponse>> signDocument({
    required String documentId,
    required String signId,
    required double coordinateX,
    required double coordinateY,
    required double signWidth,
    required double signHeight,
    required int page
  }) async {
    final response = await _apiHelper.post<SignDocumentResponse>(
      ApiEndpoint.getApiEndpoint(ApiEndpoints.signDocument),
      data : {
        'document_id' : documentId,
        'sign_id' : signId,
        'metadata' : {
          'koor_x' : coordinateX,
          'koor_y' : coordinateY,
          'width' : signWidth,
          'height' : signHeight,
          'page' : page
        }
      },
      fromJson: (json) => SignDocumentResponse.fromJson(json)
    );
    return response;
  }
}