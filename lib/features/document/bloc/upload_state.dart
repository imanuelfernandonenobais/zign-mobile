import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

class UploadState extends LoadingState {
  @override
  final ProcessingState loading;
  UploadState({
    required this.loading,
  });
  UploadState copyWith({
    ProcessingState? loading,
    ProcessingState? registerLoading
  }){
    return UploadState(
      loading : loading ?? this.loading,
    );
  }
  @override
  List<Object?> get props => [ loading ];
}