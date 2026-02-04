// lib/src/features/auth/presentation/bloc/email_verification_event.dart
// Events para Email Verification BLoC

part of 'email_verification_bloc.dart';

abstract class EmailVerificationEvent extends Equatable {
  const EmailVerificationEvent();

  @override
  List<Object?> get props => [];
}

class SendVerificationCodeEvent extends EmailVerificationEvent {
  final String email;

  const SendVerificationCodeEvent({required this.email});

  @override
  List<Object?> get props => [email];
}

class VerifyCodeEvent extends EmailVerificationEvent {
  final String email;
  final String code;

  const VerifyCodeEvent({
    required this.email,
    required this.code,
  });

  @override
  List<Object?> get props => [email, code];
}

class CheckEmailVerifiedEvent extends EmailVerificationEvent {
  final String email;

  const CheckEmailVerifiedEvent({required this.email});

  @override
  List<Object?> get props => [email];
}

class ResendCodeEvent extends EmailVerificationEvent {
  final String email;

  const ResendCodeEvent({required this.email});

  @override
  List<Object?> get props => [email];
}
