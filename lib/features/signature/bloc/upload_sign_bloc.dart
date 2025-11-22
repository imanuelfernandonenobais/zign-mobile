import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http_parser/http_parser.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/base/base_bloc.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/model/mail/mail_response_otp.dart';
import 'package:zign/core/network/api_service.dart';
import 'package:zign/core/repository/auth/auth_repository.dart';
import 'package:zign/core/repository/document/document_repository.dart';
import 'package:zign/core/repository/mail/mail_repository.dart';
import 'package:zign/core/repository/signature/signature_repository.dart';
import 'package:zign/core/utils/secure_storage.dart';
import 'package:zign/features/auth/bloc/auth_event.dart';
import 'package:zign/features/auth/bloc/auth_state.dart';
import 'package:zign/features/document/bloc/document_event.dart';
import 'package:zign/features/document/bloc/document_state.dart';
import 'package:zign/features/email/bloc/mail_event.dart';
import 'package:zign/features/email/bloc/mail_state.dart';
import 'package:path/path.dart' as p;
import 'package:zign/features/signature/bloc/upload_sign_event.dart';
import 'package:zign/features/signature/bloc/upload_sign_state.dart';

@injectable
class UploadSignBloc extends BaseBloc<UploadSignEvent , UploadSignState> {
  late final ApiService _apiService;
  late final SignatureRepository _repository;
  UploadSignBloc(this._apiService , this._repository) : super(
      UploadSignState(loading: ProcessingState(status: ProcessingStatus.idle))
  );
  @override
  void bindEvent() {
    on<UploadSignatureEvent>(_onUploadSignature);
  }
  FutureOr<void> _onUploadSignature(UploadSignatureEvent event , Emitter<UploadSignState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing)
    ));
    final faceFile = await MultipartFile.fromFile(
      event.filePath,
      filename: p.basename(event.filePath),
      contentType: MediaType('image', 'png')
    );
    List<MultipartFile> fileList = [
      faceFile,
    ];
    FormData formData = FormData.fromMap({
      'files': fileList,
    });
    final response = await _repository.uploadSignature(
        data : formData
    );
    if(response.success == true){
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.success)
      ));
    } else {
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.failure)
      ));
    }
  }
}