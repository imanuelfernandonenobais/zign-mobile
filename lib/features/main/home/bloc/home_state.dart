import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/model/document/document.dart';

class HomeState extends LoadingState {
  @override
  final ProcessingState loading;
  final ProcessingState? paginateStatus;
  final int pageLimit;
  final int curPage;
  final int triggerPageIndex;
  final List<Document>? documents;
  HomeState({
    required this.loading,
    this.paginateStatus,
    this.documents,
    this.curPage = 1,
    this.pageLimit = 10,
    this.triggerPageIndex = 9,
  });
  HomeState copyWith({
    ProcessingState? loading,
    ProcessingState? paginateStatus,
    int? curPage,
    List<Document>? documents
  }){
    return HomeState(
      loading : loading ?? this.loading,
      paginateStatus: paginateStatus ?? this.paginateStatus,
      curPage: curPage ?? this.curPage,
      documents: documents ?? this.documents
    );
  }
  @override
  List<Object?> get props => [ loading , paginateStatus , curPage , documents ];
}