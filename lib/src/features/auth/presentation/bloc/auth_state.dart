import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitialState extends AuthState {
  const AuthInitialState();
}

class AuthLoadingState extends AuthState {
  const AuthLoadingState();
}

class AuthAuthenticatedState extends AuthState {
  final User user;

  const AuthAuthenticatedState({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticatedState extends AuthState {
  const AuthUnauthenticatedState();
}

class AuthErrorState extends AuthState {
  final String message;

  const AuthErrorState({required this.message});

  @override
  List<Object?> get props => [message];
}

class AuthSuccessState extends AuthState {
  final String message;

  const AuthSuccessState({required this.message});

  @override
  List<Object?> get props => [message];
}

class AuthEmailVerificationSentState extends AuthState {
  final String email;
  final String message;

  const AuthEmailVerificationSentState({
    required this.email,
    this.message = 'Email de verificação enviado!',
  });

  @override
  List<Object?> get props => [email, message];
}

class AuthEmailVerifiedState extends AuthState {
  const AuthEmailVerifiedState();
}

class AuthEmailNotVerifiedState extends AuthState {
  final String email;

  const AuthEmailNotVerifiedState({required this.email});

  @override
  List<Object?> get props => [email];
}
