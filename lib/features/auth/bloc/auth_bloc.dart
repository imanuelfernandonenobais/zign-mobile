import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/base/base_bloc.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/network/api_service.dart';
import 'package:zign/core/repository/auth/auth_repository.dart';
import 'package:zign/features/auth/bloc/auth_event.dart';
import 'package:zign/features/auth/bloc/auth_state.dart';

@injectable
class AuthBloc extends BaseBloc<AuthEvent , AuthState> {
  late final ApiService _apiService;
  late final AuthRepository _repository;

  AuthBloc(this._apiService , this._repository) : super(
    AuthState(loading: ProcessingState(status: ProcessingStatus.processing))
  );
  @override
  void bindEvent() {
    on<AuthLoginEvent>(_loginEvent);
    on<AuthRegisterEvent>(_registerEvent);
  }
  FutureOr<void> _loginEvent(AuthLoginEvent event , Emitter<AuthState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing)
    ));
    final response = await _repository.login(
      email : event.email,
      password: event.password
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
  FutureOr<void> _registerEvent(AuthRegisterEvent event , Emitter<AuthState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing)
    ));
    final response = await _repository.register(
      email : event.email,
      password: event.password,
      confirm_password: event.confirm_password,
      name : event.name
    );
    if(response.success == true){
      emit(state.copyWith(
          loading: ProcessingState(status: ProcessingStatus.success)
      ));
    } else {
      emit(state.copyWith(
          loading: ProcessingState(status: ProcessingStatus.failure , error: ProcessingErrorInfo(code: response.error?.code, message: ""))
      ));
    }
  }
}