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
import 'package:zign/core/utils/secure_storage.dart';
import 'package:zign/features/auth/bloc/auth_event.dart';
import 'package:zign/features/auth/bloc/auth_state.dart';
import 'package:zign/features/document/bloc/document_event.dart';
import 'package:zign/features/document/bloc/document_state.dart';
import 'package:zign/features/email/bloc/mail_event.dart';
import 'package:zign/features/email/bloc/mail_state.dart';
import 'package:path/path.dart' as p;

@injectable
class DocumentBloc extends BaseBloc<DocumentEvent , DocumentState> {
  late final ApiService _apiService;
  late final DocumentRepository _repository;

  DocumentBloc(this._apiService , this._repository) : super(
      DocumentState(loading: ProcessingState(status: ProcessingStatus.idle))
  );
  @override
  void bindEvent() {
    on<UploadDocumentEvent>(_onUploadDocument);
    on<SignDocumentEvent>(_onSignDocument);
  }
  FutureOr<void> _onSignDocument(SignDocumentEvent event , Emitter<DocumentState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing)
    ));
    final response = await _repository.signDocument(
      documentId: event.documentId,
      signId : event.signId,
      coordinateX: event.coordinateX,
      coordinateY: event.coordinateY,
      signWidth: event.signWidth,
      signHeight: event.signHeight,
      page : event.page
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
  FutureOr<void> _onUploadDocument(UploadDocumentEvent event , Emitter<DocumentState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing)
    ));
    final faceFile = await MultipartFile.fromFile(
      event.filePath,
      filename: p.basename(event.filePath), // -> "face_identity"
      contentType: MediaType('application', 'pdf')
    );
    List<MultipartFile> fileList = [
      faceFile,
    ];
    FormData formData = FormData.fromMap({
      'files': fileList,
    });
    final response = await _repository.uploadDocument(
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