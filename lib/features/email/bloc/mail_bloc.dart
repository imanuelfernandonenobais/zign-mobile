import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/constants/app_constants.dart';
import 'package:zign/core/base/base_bloc.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/model/mail/mail_response_otp.dart';
import 'package:zign/core/network/api_service.dart';
import 'package:zign/core/repository/auth/auth_repository.dart';
import 'package:zign/core/repository/mail/mail_repository.dart';
import 'package:zign/core/utils/secure_storage.dart';
import 'package:zign/features/auth/bloc/auth_event.dart';
import 'package:zign/features/auth/bloc/auth_state.dart';
import 'package:zign/features/email/bloc/mail_event.dart';
import 'package:zign/features/email/bloc/mail_state.dart';

@injectable
class MailBloc extends BaseBloc<MailEvent , MailState> {
  late final ApiService _apiService;
  late final MailRepository _repository;

  MailBloc(this._apiService , this._repository) : super(
      MailState(loading: ProcessingState(status: ProcessingStatus.processing))
  );
  @override
  void bindEvent() {
    on<MailVerifyOtpEvent>(_mailVerifyOtp);
  }
  FutureOr<void> _mailVerifyOtp(MailVerifyOtpEvent event , Emitter<MailState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing)
    ));
    final response = await _repository.verifyOtp(
      email : event.email,
      otp : event.otp
    );
    if(response.success == true){
      await SecureStorage().write(AppConstants.ACCESS_TOKEN, response.data?.token ?? "");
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