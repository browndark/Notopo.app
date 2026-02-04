import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckStatusEvent extends AuthEvent {
  const AuthCheckStatusEvent();
}

class AuthLoginEvent extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginEvent({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthSignupEvent extends AuthEvent {
  final String email;
  final String password;
  final String name;
  final String confirmPassword;

  const AuthSignupEvent({
    required this.email,
    required this.password,
    required this.name,
    required this.confirmPassword,
  });

  @override
  List<Object?> get props => [email, password, name, confirmPassword];
}

class AuthLogoutEvent extends AuthEvent {
  const AuthLogoutEvent();
}

class AuthGoogleSignInEvent extends AuthEvent {
  const AuthGoogleSignInEvent();
}

class AuthSendVerificationEmailEvent extends AuthEvent {
  const AuthSendVerificationEmailEvent();
}

class AuthCheckEmailVerifiedEvent extends AuthEvent {
  const AuthCheckEmailVerifiedEvent();
}

class AuthResendVerificationEmailEvent extends AuthEvent {
  const AuthResendVerificationEmailEvent();
}
