import 'package:zign/core/base/state/loading_state.dart';
import 'package:zign/core/base/state/processing_state.dart';
import 'package:zign/core/model/document/document.dart';
import 'package:zign/core/model/profile/profile_user_response.dart';

class ProfileState extends LoadingState {
  @override
  final ProcessingState loading;
  final ProfileUserResponse? profileUserResponse;
  ProfileState({
    required this.loading,
    this.profileUserResponse
  });
  ProfileState copyWith({
    ProcessingState? loading,
    ProfileUserResponse? profileUserResponse
  }){
    return ProfileState(
      loading : loading ?? this.loading,
      profileUserResponse: profileUserResponse ?? this.profileUserResponse
    );
  }
  @override
  List<Object?> get props => [ loading , profileUserResponse ];
}