// lib/src/features/auth/presentation/bloc/email_verification_bloc.dart
// BLoC para gerenciar estado de verificação de email

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:no_topo/src/features/auth/data/datasources/email_verification_service_real.dart';

part 'email_verification_event.dart';
part 'email_verification_state.dart';

class EmailVerificationBloc
    extends Bloc<EmailVerificationEvent, EmailVerificationState> {
  final EmailVerificationService _emailVerificationService;

  EmailVerificationBloc({
    required EmailVerificationService emailVerificationService,
  })  : _emailVerificationService = emailVerificationService,
        super(const EmailVerificationInitialState()) {
    on<SendVerificationCodeEvent>(_onSendVerificationCode);
    on<VerifyCodeEvent>(_onVerifyCode);
    on<CheckEmailVerifiedEvent>(_onCheckEmailVerified);
    on<ResendCodeEvent>(_onResendCode);
  }

  Future<void> _onSendVerificationCode(
    SendVerificationCodeEvent event,
    Emitter<EmailVerificationState> emit,
  ) async {
    emit(const EmailVerificationLoadingState());

    try {
      final success =
          await _emailVerificationService.sendVerificationCode(event.email);

      if (success) {
        emit(EmailVerificationCodeSentState(email: event.email));
      } else {
        emit(const EmailVerificationErrorState(
          'Erro ao enviar código. Verifique seu email.',
        ));
      }
    } catch (e) {
      emit(EmailVerificationErrorState('Erro: $e'));
    }
  }

  Future<void> _onVerifyCode(
    VerifyCodeEvent event,
    Emitter<EmailVerificationState> emit,
  ) async {
    emit(const EmailVerificationLoadingState());

    try {
      final success = await _emailVerificationService.verifyCode(
        event.email,
        event.code,
      );

      if (success) {
        emit(EmailVerificationSuccessState(email: event.email));
      } else {
        emit(const EmailVerificationErrorState(
          'Código inválido ou expirado.',
        ));
      }
    } catch (e) {
      emit(EmailVerificationErrorState('Erro: $e'));
    }
  }

  Future<void> _onCheckEmailVerified(
    CheckEmailVerifiedEvent event,
    Emitter<EmailVerificationState> emit,
  ) async {
    try {
      final isVerified =
          await _emailVerificationService.isEmailVerified(event.email);

      if (isVerified) {
        emit(EmailVerificationSuccessState(email: event.email));
      } else {
        emit(const EmailVerificationInitialState());
      }
    } catch (e) {
      emit(EmailVerificationErrorState('Erro: $e'));
    }
  }

  Future<void> _onResendCode(
    ResendCodeEvent event,
    Emitter<EmailVerificationState> emit,
  ) async {
    emit(const EmailVerificationLoadingState());

    try {
      final success =
          await _emailVerificationService.sendVerificationCode(event.email);

      if (success) {
        emit(EmailVerificationCodeSentState(
          email: event.email,
          isResend: true,
        ));
      } else {
        emit(const EmailVerificationErrorState(
          'Erro ao reenviar código.',
        ));
      }
    } catch (e) {
      emit(EmailVerificationErrorState('Erro: $e'));
    }
  }
}
