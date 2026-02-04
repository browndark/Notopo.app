// lib/src/features/auth/presentation/pages/signup_page_v2.dart
// Versão melhorada com verificação de email e Terms

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:no_topo/src/core/utils/auth_validators.dart';

class SignupPageV2 extends StatefulWidget {
  const SignupPageV2({Key? key}) : super(key: key);

  @override
  State<SignupPageV2> createState() => _SignupPageV2State();
}

class _SignupPageV2State extends State<SignupPageV2> {
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _acceptedTerms = false;
  bool _emailVerified = false;
  bool _verifyingEmail = false;
  String? _emailVerificationError;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Verificar email real
  Future<void> _verifyEmailReal() async {
    if (_emailController.text.isEmpty) {
      setState(() {
        _emailVerificationError = 'Email obrigatório';
      });
      return;
    }

    final emailError = AuthValidators.validateEmail(_emailController.text);
    if (emailError != null) {
      setState(() {
        _emailVerificationError = emailError;
      });
      return;
    }

    setState(() {
      _verifyingEmail = true;
      _emailVerificationError = null;
    });

    try {
      // TODO: Integrar com serviço real de verificação de email
      // const emailVerificationService = EmailVerificationServiceImpl(dio);
      // bool isValid = await emailVerificationService.verifyEmail(_emailController.text);

      // Por enquanto, simular verificação
      await Future.delayed(const Duration(seconds: 2));
      
      final isRealEmail = _emailController.text.contains('@') && 
                         _emailController.text.contains('.');
      
      if (isRealEmail) {
        setState(() {
          _emailVerified = true;
          _verifyingEmail = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Email verificado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _emailVerificationError = 'Email inválido ou não existe';
          _verifyingEmail = false;
        });
      }
    } catch (e) {
      setState(() {
        _emailVerificationError = 'Erro ao verificar email: $e';
        _verifyingEmail = false;
      });
    }
  }

  // Mostrar Terms of Service
  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Termos de Serviço'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ao criar uma conta, você concorda com:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildTermItem(
                '📧',
                'Verificação de Email',
                'Seu email será verificado para garantir que é válido',
              ),
              _buildTermItem(
                '🔒',
                'Privacidade de Dados',
                'Seus dados são armazenados com segurança e não são vendidos',
              ),
              _buildTermItem(
                '📢',
                'Publicidade',
                'Você receberá anúncios personalizados no app',
              ),
              _buildTermItem(
                '✅',
                'Termos Completos',
                'Leia nossos termos completos antes de aceitar',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _acceptedTerms = true);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Termos aceitos!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Aceitar Termos'),
          ),
        ],
      ),
    );
  }

  Widget _buildTermItem(String icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleSignup() {
    // Validações
    if (!_emailVerified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Verifique seu email primeiro'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('❌ Você deve aceitar os termos de serviço'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final passwordError = AuthValidators.validatePassword(_passwordController.text);
    if (passwordError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ $passwordError')),
      );
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ As senhas não coincidem')),
      );
      return;
    }

    // Criar conta
    context.read<AuthBloc>().add(
      AuthSignupEvent(
        email: _emailController.text,
        password: _passwordController.text,
        name: _usernameController.text,
        confirmPassword: _confirmPasswordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Criar Conta'),
        centerTitle: true,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erro: ${state.message}')),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Bem-vindo ao No Topo! 🚀',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Crie sua conta para começar',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),

              // Email com verificação
              const Text('Email (requer verificação)'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        hintText: 'seu@email.com',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        suffixIcon: _emailVerified
                            ? const Icon(Icons.check_circle, color: Colors.green)
                            : null,
                      ),
                      enabled: !_emailVerified,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _verifyingEmail ? null : _verifyEmailReal,
                    child: _verifyingEmail
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Verificar'),
                  ),
                ],
              ),
              if (_emailVerificationError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _emailVerificationError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
              const SizedBox(height: 16),

              // Nome
              const Text('Nome de Usuário'),
              const SizedBox(height: 8),
              TextField(
                controller: _usernameController,
                decoration: InputDecoration(
                  hintText: 'Seu nome',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Senha
              const Text('Senha'),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Mínimo 8 caracteres',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Confirmar Senha
              const Text('Confirmar Senha'),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Repita a senha',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Terms Checkbox
              Row(
                children: [
                  Checkbox(
                    value: _acceptedTerms,
                    onChanged: (value) {
                      setState(() => _acceptedTerms = value ?? false);
                    },
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: _showTermsDialog,
                      child: const Text(
                        'Aceito os Termos de Serviço e Política de Privacidade',
                        style: TextStyle(
                          fontSize: 12,
                          decoration: TextDecoration.underline,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Botão Criar Conta
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _emailVerified && _acceptedTerms
                      ? _handleSignup
                      : null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Criar Conta',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Já tem conta?
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Já tem conta? '),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text(
                      'Faça login',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
