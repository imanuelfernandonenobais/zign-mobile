import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

class MailState extends LoadingState {
  @override
  final ProcessingState loading;
  MailState({
    required this.loading,
  });
  MailState copyWith({
    ProcessingState? loading,
    ProcessingState? registerLoading
  }){
    return MailState(
      loading : loading ?? this.loading,
    );
  }
  @override
  List<Object?> get props => [ loading ];
}