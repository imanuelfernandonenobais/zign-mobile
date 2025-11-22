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
import 'package:zign/features/main/home/bloc/home_event.dart';
import 'package:zign/features/main/home/bloc/home_state.dart';

@injectable
class HomeBloc extends BaseBloc<HomeEvent , HomeState> {
  late final ApiService _apiService;
  late final DocumentRepository _repository;

  HomeBloc(this._apiService , this._repository) : super(
      HomeState(loading: ProcessingState(status: ProcessingStatus.processing))
  );
  @override
  void bindEvent() {
    on<HomeFetchDocumentsEvent>(_onFetchDocuments);
    on<HomeFetchMoreDocumentsEvent>(_onFetchMoreDocuments);
  }
  FutureOr<void> _onFetchDocuments(HomeFetchDocumentsEvent event , Emitter<HomeState> emit) async {
    emit(state.copyWith(
      loading: ProcessingState(status: ProcessingStatus.processing),
      curPage: 1
    ));
    final response = await _repository.fetchDocuments(page: state.curPage, limit: state.pageLimit);
    if(response.success == true){
      await Future.delayed(const Duration(milliseconds: 300));
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.success),
        documents: response.data?.rowsData?.docs
      ));
    } else {
      emit(state.copyWith(
        loading: ProcessingState(status: ProcessingStatus.failure)
      ));
    }
  }
  FutureOr<void> _onFetchMoreDocuments(HomeFetchMoreDocumentsEvent event , Emitter<HomeState> emit) async {
    emit(state.copyWith(
        paginateStatus: ProcessingState(status: ProcessingStatus.processing),
        curPage: state.curPage + 1
    ));
    final response = await _repository.fetchDocuments(page : state.curPage , limit : state.pageLimit);
    if(response.success == true){
      final List<Document> updatedList = [...state.documents ?? []];
      updatedList.addAll(response.data?.rowsData?.docs ?? []);
      emit(state.copyWith(
          paginateStatus: ProcessingState(status: ProcessingStatus.success),
          documents: updatedList
      ));
    } else {
      emit(state.copyWith(
          paginateStatus: ProcessingState(status: ProcessingStatus.failure),
          curPage: state.curPage - 1
      ));
    }
  }
}