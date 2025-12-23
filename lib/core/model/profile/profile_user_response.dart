import 'package:json_annotation/json_annotation.dart';

part 'profile_user_response.g.dart';

@JsonSerializable()
class ProfileUserResponse {
  final String? id;
  final String? name;
  final String? email;
  final bool? is_email_verified;
  final bool? is_verified;
  final bool? is_face_recognized;
  final String? profile_picture;
  ProfileUserResponse({this.id , this.name , this.email , this.is_email_verified , this.is_verified,
  this.is_face_recognized,this.profile_picture});
  factory ProfileUserResponse.fromJson(Map<String , dynamic> json) => _$ProfileUserResponseFromJson(json);
  Map<String , dynamic> toJson() => _$ProfileUserResponseToJson(this);
}