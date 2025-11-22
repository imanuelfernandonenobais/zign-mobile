import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

class UploadSignState extends LoadingState {
  @override
  final ProcessingState loading;
  UploadSignState({
    required this.loading,
  });
  UploadSignState copyWith({
    ProcessingState? loading,
    ProcessingState? registerLoading
  }){
    return UploadSignState(
      loading : loading ?? this.loading,
    );
  }
  @override
  List<Object?> get props => [ loading ];
}