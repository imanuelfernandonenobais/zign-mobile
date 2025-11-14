import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

class AuthState extends LoadingState {
  @override
  final ProcessingState loading;
  final ProcessingState? registerLoading;
  AuthState({
    required this.loading,
    this.registerLoading
  });
  AuthState copyWith({
    ProcessingState? loading,
    ProcessingState? registerLoading
  }){
    return AuthState(
      loading : loading ?? this.loading,
      registerLoading: registerLoading ?? this.registerLoading
    );
  }
  @override
  List<Object?> get props => [ loading , registerLoading ];
}