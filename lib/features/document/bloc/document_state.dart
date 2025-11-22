import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

class DocumentState extends LoadingState {
  @override
  final ProcessingState loading;
  DocumentState({
    required this.loading,
  });
  DocumentState copyWith({
    ProcessingState? loading,
    ProcessingState? registerLoading
  }){
    return DocumentState(
      loading : loading ?? this.loading,
    );
  }
  @override
  List<Object?> get props => [ loading ];
}