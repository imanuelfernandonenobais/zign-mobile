import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

class KycState extends LoadingState {
  @override
  final ProcessingState loading;
  final ProcessingState? registerLoading;
  KycState({
    required this.loading,
    this.registerLoading
  });
  KycState copyWith({
    ProcessingState? loading,
    ProcessingState? registerLoading
  }){
    return KycState(
      loading : loading ?? this.loading,
      registerLoading: registerLoading ?? this.registerLoading
    );
  }
  @override
  List<Object?> get props => [ loading , registerLoading ];
}