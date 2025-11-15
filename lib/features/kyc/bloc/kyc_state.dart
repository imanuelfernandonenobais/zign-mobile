import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

class KycState extends LoadingState {
  @override
  final ProcessingState loading;
  KycState({
    required this.loading,
  });
  KycState copyWith({
    ProcessingState? loading,
    ProcessingState? registerLoading
  }){
    return KycState(
      loading : loading ?? this.loading,
    );
  }
  @override
  List<Object?> get props => [ loading ];
}