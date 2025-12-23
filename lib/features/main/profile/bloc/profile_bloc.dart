import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http_parser/http_parser.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/base/base_bloc.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/model/document/document.dart';
import 'package:zign/core/network/api_service.dart';
import 'package:zign/core/repository/auth/auth_repository.dart';
import 'package:zign/core/repository/document/document_repository.dart';
import 'package:path/path.dart' as p;
import 'package:zign/core/repository/profile/profile_repository.dart';
import 'package:zign/features/main/home/bloc/home_event.dart';
import 'package:zign/features/main/home/bloc/home_state.dart';
import 'package:zign/features/main/profile/bloc/profile_event.dart';
import 'package:zign/features/main/profile/bloc/profile_state.dart';

@injectable
class ProfileBloc extends BaseBloc<ProfileEvent , ProfileState> {
  late final ApiService _apiService;
  late final ProfileRepository _repository;

  ProfileBloc(this._apiService , this._repository) : super(
      ProfileState(loading: ProcessingState(status: ProcessingStatus.idle))
  );
  @override
  void bindEvent() {
    on<FetchProfileEvent>(_onFetchProfile);
  }
  FutureOr<void> _onFetchProfile(FetchProfileEvent event , Emitter<ProfileState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing)
    ));
    final response = await _repository.fetchUserProfile();
    print("success : ${response.success.toString()}");
    if(response.success == true){
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.success),
        profileUserResponse: response.data
      ));
    } else {
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.failure)
      ));
    }
  }
}