// lib/src/features/auth/presentation/bloc/email_verification_state.dart
// States para Email Verification BLoC

part of 'email_verification_bloc.dart';

abstract class EmailVerificationState extends Equatable {
  const EmailVerificationState();

  @override
  List<Object?> get props => [];
}

class EmailVerificationInitialState extends EmailVerificationState {
  const EmailVerificationInitialState();
}

class EmailVerificationLoadingState extends EmailVerificationState {
  const EmailVerificationLoadingState();
}

class EmailVerificationCodeSentState extends EmailVerificationState {
  final String email;
  final bool isResend;

  const EmailVerificationCodeSentState({
    required this.email,
    this.isResend = false,
  });

  @override
  List<Object?> get props => [email, isResend];
}

class EmailVerificationSuccessState extends EmailVerificationState {
  final String email;

  const EmailVerificationSuccessState({required this.email});

  @override
  List<Object?> get props => [email];
}

class EmailVerificationErrorState extends EmailVerificationState {
  final String message;

  const EmailVerificationErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
