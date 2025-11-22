import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/model/document/document.dart';
import 'package:zign/core/model/signature/signature.dart';

class SignatureState extends LoadingState {
  @override
  final ProcessingState loading;
  final ProcessingState? paginateStatus;
  final int pageLimit;
  final int curPage;
  final int triggerPageIndex;
  final List<Signature>? signatures;
  SignatureState({
    required this.loading,
    this.paginateStatus,
    this.signatures,
    this.curPage = 1,
    this.pageLimit = 10,
    this.triggerPageIndex = 9,
  });
  SignatureState copyWith({
    ProcessingState? loading,
    ProcessingState? paginateStatus,
    int? curPage,
    List<Signature>? signatures
  }){
    return SignatureState(
      loading : loading ?? this.loading,
      paginateStatus: paginateStatus ?? this.paginateStatus,
      curPage: curPage ?? this.curPage,
      signatures: signatures ?? this.signatures
    );
  }
  @override
  List<Object?> get props => [ loading , paginateStatus , curPage , signatures ];
}