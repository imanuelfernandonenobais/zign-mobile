import 'package:zign/core/base/base_event.dart';

class AuthEvent extends BaseEvent {}

class AuthLoginEvent extends AuthEvent {
  final String email;
  final String password;
  AuthLoginEvent({required this.email , required this.password});
}

class AuthRegisterEvent extends AuthEvent {
  final String email;
  final String password;
  final String confirm_password;
  final String name;
  AuthRegisterEvent({required this.email , required this.password , required this.confirm_password , required this.name});
}