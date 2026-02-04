// lib/src/features/auth/presentation/pages/email_verification_page.dart
// Página de verificação de email usando Firebase Auth

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:no_topo/src/core/constants/app_colors.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_state.dart';

class EmailVerificationPage extends StatefulWidget {
  final String email;
  final VoidCallback? onSuccess;

  const EmailVerificationPage({
    Key? key,
    required this.email,
    this.onSuccess,
  }) : super(key: key);

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  bool _canResend = false;
  int _secondsRemaining = 60;
  bool _isCheckingVerification = false;
  Timer? _resendTimer;
  Timer? _verificationCheckTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    _startVerificationCheck();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsRemaining--;
          if (_secondsRemaining <= 0) {
            _canResend = true;
            timer.cancel();
          }
        });
      }
    });
  }

  void _startVerificationCheck() {
    // Verifica a cada 3 segundos se o email foi verificado
    _verificationCheckTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      if (mounted) {
        await _checkEmailVerified();
      }
    });
  }

  Future<void> _checkEmailVerified() async {
    if (_isCheckingVerification) return;
    
    setState(() {
      _isCheckingVerification = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.reload();
        final refreshedUser = FirebaseAuth.instance.currentUser;
        
        if (refreshedUser != null && refreshedUser.emailVerified) {
          _verificationCheckTimer?.cancel();
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Email verificado com sucesso!'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
            
            widget.onSuccess?.call();
            
            // Emitir evento de autenticação completa
            context.read<AuthBloc>().add(AuthCheckEmailVerifiedEvent());
            
            // Aguardar um pouco e voltar
            await Future.delayed(const Duration(seconds: 1));
            if (mounted) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Erro ao verificar email: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingVerification = false;
        });
      }
    }
  }

  Future<void> _resendVerificationEmail() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.sendEmailVerification();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('📧 Email de verificação reenviado!'),
              backgroundColor: Colors.blue,
            ),
          );
          
          setState(() {
            _canResend = false;
            _secondsRemaining = 60;
          });
          _startResendTimer();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erro ao reenviar: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _verificationCheckTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificar Email'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Fazer logout ao voltar
            context.read<AuthBloc>().add(AuthLogoutEvent());
            Navigator.pop(context, false);
          },
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthEmailVerifiedState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Email verificado com sucesso!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              
              // Ícone animado
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mark_email_unread_outlined,
                  size: 80,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 32),
              
              Text(
                'Verifique seu Email',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              
              Text(
                'Enviamos um link de verificação para:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey500,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              
              Text(
                widget.email,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Card de instruções
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.blue.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Colors.blue,
                      size: 28,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Instruções:',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Abra seu email\n'
                      '2. Clique no link de verificação\n'
                      '3. Volte para o app\n\n'
                      '⏳ Esta página atualiza automaticamente',
                      textAlign: TextAlign.center,
                      style: TextStyle(height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Indicador de verificação
              if (_isCheckingVerification)
                const Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text('Verificando...'),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Botão verificar manualmente
              ElevatedButton.icon(
                onPressed: _checkEmailVerified,
                icon: const Icon(Icons.refresh),
                label: const Text('Já cliquei no link'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 16),

              // Reenviar email
              if (_canResend)
                OutlinedButton.icon(
                  onPressed: _resendVerificationEmail,
                  icon: const Icon(Icons.send),
                  label: const Text('Reenviar email'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                )
              else
                Center(
                  child: Text(
                    'Reenviar em $_secondsRemaining segundos',
                    style: const TextStyle(
                      color: AppColors.grey500,
                      fontSize: 14,
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // Verificar spam
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Não encontrou? Verifique a pasta de spam.',
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Botão usar outro email
              TextButton(
                onPressed: () {
                  context.read<AuthBloc>().add(AuthLogoutEvent());
                  Navigator.pop(context, false);
                },
                child: const Text('Usar outro email'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
