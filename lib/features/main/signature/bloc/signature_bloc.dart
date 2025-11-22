import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http_parser/http_parser.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/core/base/base_bloc.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/model/document/document.dart';
import 'package:zign/core/model/signature/signature.dart';
import 'package:zign/core/network/api_service.dart';
import 'package:zign/core/repository/auth/auth_repository.dart';
import 'package:zign/core/repository/document/document_repository.dart';
import 'package:path/path.dart' as p;
import 'package:zign/core/repository/signature/signature_repository.dart';
import 'package:zign/features/main/home/bloc/home_event.dart';
import 'package:zign/features/main/home/bloc/home_state.dart';
import 'package:zign/features/main/signature/bloc/signature_event.dart';
import 'package:zign/features/main/signature/bloc/signature_state.dart';

@injectable
class SignatureBloc extends BaseBloc<SignatureEvent , SignatureState> {
  late final ApiService _apiService;
  late final SignatureRepository _repository;

  SignatureBloc(this._apiService , this._repository) : super(
      SignatureState(loading: ProcessingState(status: ProcessingStatus.processing))
  );
  @override
  void bindEvent() {
    on<FetchSignaturesEvent>(_onFetchSignatures);
    on<FetchMoreSignaturesEvent>(_onFetchMoreSignatures);
  }
  FutureOr<void> _onFetchSignatures(FetchSignaturesEvent event , Emitter<SignatureState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing),
      curPage: 1
    ));
    final response = await _repository.fetchSignatures(page: state.curPage, limit: state.pageLimit);
    if(response.success == true){
      await Future.delayed(const Duration(milliseconds: 300));
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.success),
        signatures: response.data?.rowsData?.docs
      ));
    } else {
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.failure)
      ));
    }
  }
  FutureOr<void> _onFetchMoreSignatures(FetchMoreSignaturesEvent event , Emitter<SignatureState> emit) async {
    emit(state.copyWith(
        paginateStatus: ProcessingState(status: ProcessingStatus.processing),
        curPage: state.curPage + 1
    ));
    final response = await _repository.fetchSignatures(page : state.curPage , limit : state.pageLimit);
    if(response.success == true){
      final List<Signature> updatedList = [...state.signatures ?? []];
      updatedList.addAll(response.data?.rowsData?.docs ?? []);
      emit(state.copyWith(
          paginateStatus: ProcessingState(status: ProcessingStatus.success),
          signatures: updatedList
      ));
    } else {
      emit(state.copyWith(
          paginateStatus: ProcessingState(status: ProcessingStatus.failure),
          curPage: state.curPage - 1
      ));
    }
  }
}