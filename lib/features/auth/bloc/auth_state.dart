import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';

class AuthState extends LoadingState {
  @override
  final ProcessingState loading;
  AuthState({
    required this.loading
  });
  AuthState copyWith({
    ProcessingState? loading,
  }){
    return AuthState(
      loading : loading ?? this.loading,
    );
  }
  @override
  List<Object?> get props => [ loading ];
}