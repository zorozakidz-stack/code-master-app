import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class CheckLoginStatus extends AuthEvent {}

class LoginWithGoogle extends AuthEvent {}

class LoginWithFacebook extends AuthEvent {}

class Logout extends AuthEvent {}

class ContinueAsGuest extends AuthEvent {}
