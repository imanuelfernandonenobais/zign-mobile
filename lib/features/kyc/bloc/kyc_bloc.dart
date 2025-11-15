import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http_parser/http_parser.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/base/base_bloc.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/network/api_service.dart';
import 'package:zign/core/repository/auth/auth_repository.dart';
import 'package:zign/core/repository/kyc/kyc_repository.dart';
import 'package:zign/features/auth/bloc/auth_event.dart';
import 'package:zign/features/auth/bloc/auth_state.dart';
import 'package:zign/features/kyc/bloc/kyc_event.dart';
import 'package:zign/features/kyc/bloc/kyc_state.dart';

@injectable
class KycBloc extends BaseBloc<KycEvent , KycState> {
  late final ApiService _apiService;
  late final KycRepository _repository;

  KycBloc(this._apiService , this._repository) : super(
    KycState(loading: ProcessingState(status: ProcessingStatus.processing))
  );
  @override
  void bindEvent() {
    on<KycKtpVerifyEvent>(_onKycKtpVerifyEvent);
  }
  FutureOr<void> _onKycKtpVerifyEvent(KycKtpVerifyEvent event , Emitter<KycState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing)
    ));
    final formData = FormData.fromMap({
      'card_identity': await MultipartFile.fromFile(
        event.croppedKtpImage,
        contentType: MediaType('image', 'jpeg'),
      ),
      'face_identity' : await MultipartFile.fromFile(
        event.croppedFaceImage,
        contentType: MediaType('image' , 'jpeg')
      )
    });
    final response = await _repository.verifyKtp(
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