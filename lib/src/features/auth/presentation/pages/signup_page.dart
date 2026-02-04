import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import 'dart:async';
import 'package:no_topo/src/core/constants/app_colors.dart';
import 'package:no_topo/src/core/constants/app_strings.dart';
import 'package:no_topo/src/core/utils/auth_validators.dart';
import 'package:no_topo/src/core/services/email_service.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/google_signin_bloc.dart';
import 'package:no_topo/src/features/auth/presentation/pages/terms_of_service_page.dart';
import 'package:no_topo/src/features/auth/presentation/pages/email_verification_page.dart';
import 'package:no_topo/src/features/auth/presentation/bloc/email_verification_bloc.dart';
import 'package:no_topo/src/features/auth/presentation/widgets/google_signin_button.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({Key? key}) : super(key: key);

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  
  // Email verification and terms
  bool _emailVerified = false;
  bool _acceptedTerms = false;
  bool _verifyingEmail = false;
  String? _emailVerificationError;
  
  // Código de verificação temporário
  String _tempVerificationCode = '';
  String _tempVerificationEmail = '';
  DateTime? _codeExpiryTime;
  Timer? _expiryTimer;

  bool _isMobileApp() {
    try {
      return Platform.isAndroid || Platform.isIOS;
    } catch (e) {
      return false;
    }
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Verificar email REAL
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
      // Enviar código de verificação via Cloud Function + AWS SES
      final response = await _sendVerificationCode(_emailController.text);
      
      if (!response['success']) {
        setState(() {
          _emailVerificationError = response['message'] ?? 'Erro ao enviar código';
          _verifyingEmail = false;
        });
        return;
      }

      if (!mounted) return;

      // Mostrar diálogo para inserir código
      final verificationCode = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _buildVerificationCodeDialog(),
      );

      if (verificationCode != null && verificationCode.isNotEmpty) {
        // Validar código
        final isValid = await _validateVerificationCode(
          _emailController.text,
          verificationCode,
        );

        if (isValid) {
          setState(() {
            _emailVerified = true;
            _verifyingEmail = false;
          });

          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Email verificado com sucesso!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          setState(() {
            _emailVerificationError = 'Código inválido ou expirado';
            _verifyingEmail = false;
          });
        }
      } else {
        setState(() {
          _emailVerificationError = 'Verificação cancelada';
          _verifyingEmail = false;
        });
      }
    } catch (e) {
      setState(() {
        _emailVerificationError = 'Erro ao verificar email: ${e.toString()}';
        _verifyingEmail = false;
      });
    }
  }

  // Enviar código de verificação para o email REAL
  Future<Map<String, dynamic>> _sendVerificationCode(String email) async {
    try {
      // Gerar código de 6 dígitos
      final verificationCode = _generateVerificationCode();
      
      // Armazenar código temporário
      _tempVerificationCode = verificationCode;
      _tempVerificationEmail = email;
      _codeExpiryTime = DateTime.now().add(const Duration(minutes: 5)); // 5 minutos
      
      // Tentar enviar email real via EmailJS
      final emailResult = await EmailService.sendVerificationCode(
        toEmail: email,
        code: verificationCode,
        userName: _usernameController.text.isNotEmpty 
            ? _usernameController.text 
            : 'Usuário',
      );
      
      // Log para debug
      debugPrint('📧 Código enviado para: $email');
      
      if (!emailResult['success']) {
        return {
          'success': false, 
          'message': 'Erro ao enviar email. Verifique o endereço.',
        };
      }
      
      return {'success': true, 'message': 'Código enviado para $email'};
    } catch (e) {
      return {'success': false, 'message': 'Erro ao enviar código: $e'};
    }
  }

  // Validar código de verificação
  Future<bool> _validateVerificationCode(String email, String code) async {
    try {
      // Verificar se expirou
      if (_codeExpiryTime == null || DateTime.now().isAfter(_codeExpiryTime!)) {
        print('❌ Código expirado');
        return false;
      }
      
      // Comparar com código armazenado
      final isValid = code == _tempVerificationCode && email == _tempVerificationEmail;
      
      if (isValid) {
        print('✅ Código validado com sucesso');
        _tempVerificationCode = ''; // Limpar código após uso
      } else {
        print('❌ Código inválido');
      }
      
      return isValid;
    } catch (e) {
      print('Erro ao validar código: $e');
      return false;
    }
  }

  // Gerar código de verificação (6 dígitos)
  String _generateVerificationCode() {
    return (100000 + (DateTime.now().millisecondsSinceEpoch % 900000)).toString();
  }

  // Dialog para inserir código
  Widget _buildVerificationCodeDialog() {
    final codeController = TextEditingController();
    
    return StatefulBuilder(
      builder: (context, setState) {
        // Timer para mostrar tempo restante
        Timer.periodic(const Duration(seconds: 1), (timer) {
          if (_codeExpiryTime == null) {
            timer.cancel();
            return;
          }
          
          final remaining = _codeExpiryTime!.difference(DateTime.now());
          if (remaining.isNegative) {
            timer.cancel();
            if (mounted) Navigator.pop(context);
          }
        });
        
        final remaining = _codeExpiryTime?.difference(DateTime.now()) ?? Duration.zero;
        final minutes = remaining.inMinutes;
        final seconds = remaining.inSeconds % 60;
        
        return AlertDialog(
          title: const Text('Verificar Email'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Enviamos um código de 6 dígitos para:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                _emailController.text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              // Timer - código expira em 5 minutos
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: remaining.inSeconds < 60 ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Válido por: ${minutes}m ${seconds}s',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: remaining.inSeconds < 60 ? Colors.red : Colors.green,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: codeController,
                decoration: InputDecoration(
                  labelText: 'Insira o código recebido por email',
                  hintText: '123456',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (codeController.text.length == 6) {
                  Navigator.pop(context, codeController.text);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Insira o código')),
                  );
                }
              },
              child: const Text('Verificar'),
            ),
          ],
        );
      },
    );
  }

  // Mostrar Terms of Service
  void _showTermsDialog() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TermsOfServicePage(
          onAccept: () {
            setState(() => _acceptedTerms = true);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Termos aceitos!'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          },
          onReject: () {
            setState(() => _acceptedTerms = false);
          },
        ),
      ),
    );
  }

  void _handleSignup() {
    // Validar email verificado
    if (!_emailVerified) {
      _showErrorSnackBar('❌ Verifique seu email primeiro');
      return;
    }

    // Validar termos aceitos
    if (!_acceptedTerms) {
      _showErrorSnackBar('❌ Você deve aceitar os Termos de Serviço');
      return;
    }

    if (_formKey.currentState!.validate()) {
      // Validações adicionais
      final email = _emailController.text.trim();
      final username = _usernameController.text.trim();
      final password = _passwordController.text;
      final confirmPassword = _confirmPasswordController.text;

      // Verifica campos vazios
      if (email.isEmpty || username.isEmpty || password.isEmpty) {
        _showErrorSnackBar('Todos os campos são obrigatórios');
        return;
      }

      // Valida email
      final emailError = AuthValidators.validateEmail(email);
      if (emailError != null) {
        _showErrorSnackBar(emailError);
        return;
      }

      // Valida nome
      final nameError = AuthValidators.validateName(username);
      if (nameError != null) {
        _showErrorSnackBar(nameError);
        return;
      }

      // Valida senha
      final passwordError = AuthValidators.validatePassword(password);
      if (passwordError != null) {
        _showErrorSnackBar(passwordError);
        return;
      }

      // Verifica se as senhas coincidem
      if (password != confirmPassword) {
        _showErrorSnackBar('As senhas não coincidem');
        return;
      }

      context.read<AuthBloc>().add(
        AuthSignupEvent(
          email: AuthValidators.sanitizeEmail(email),
          password: password,
          name: AuthValidators.sanitizeName(username),
          confirmPassword: confirmPassword,
        ),
      );
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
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
      body: SafeArea(
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthEmailVerificationSentState) {
              // Navegar para página de verificação de email
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => EmailVerificationPage(email: state.email),
                ),
              );
            } else if (state is AuthSuccessState) {
              _showErrorSnackBar('Conta criada com sucesso!');
              _emailController.clear();
              _usernameController.clear();
              _passwordController.clear();
              _confirmPasswordController.clear();
            } else if (state is AuthAuthenticatedState) {
              // Auto-login após signup sucesso - navega para home
              _emailController.clear();
              _usernameController.clear();
              _passwordController.clear();
              _confirmPasswordController.clear();
              // ignore: use_build_context_synchronously
              Navigator.of(context).pushReplacementNamed('/home');
            } else if (state is AuthErrorState) {
              _showErrorSnackBar(state.message);
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Junte-se ao No Topo',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Crie sua conta para começar a votar',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.grey500,
                        ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Email Field com verificação
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Email (requer verificação)'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              enabled: !_emailVerified && context.read<AuthBloc>().state is! AuthLoadingState,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                prefixIcon: const Icon(Icons.email_outlined),
                                hintText: 'seu@email.com',
                                suffixIcon: _emailVerified
                                    ? const Icon(Icons.check_circle, color: Colors.green)
                                    : null,
                              ),
                              validator: (value) => value?.isEmpty ?? true ? null : AuthValidators.validateEmail(value!),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _verifyingEmail || _emailVerified ? null : _verifyEmailReal,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            ),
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
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Username Field
                  TextFormField(
                    controller: _usernameController,
                    enabled: context.read<AuthBloc>().state is! AuthLoadingState,
                    decoration: InputDecoration(
                      labelText: 'Nome de Usuário',
                      prefixIcon: const Icon(Icons.person_outline),
                      hintText: 'seu nome',
                    ),
                    validator: (value) => value?.isEmpty ?? true ? null : AuthValidators.validateName(value!),
                  ),
                  const SizedBox(height: 16),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      prefixIcon: const Icon(Icons.lock_outline),
                      hintText: 'Min. 8 caracteres + especial',
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) => value?.isEmpty ?? true ? null : AuthValidators.validatePassword(value!),
                  ),
                  const SizedBox(height: 12),
                  
                  // Password Strength Indicator
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'Requisitos: 8+ caracteres, letras, números e caracteres especiais (@, !, %, etc)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.grey500,
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Confirm Password Field
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirmPassword,
                    decoration: InputDecoration(
                      labelText: 'Confirmar Senha',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword =
                                !_obscureConfirmPassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Confirmação de senha obrigatória';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Terms of Service Checkbox
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _acceptedTerms,
                        onChanged: (value) {
                          if (value == true) {
                            _showTermsDialog();
                          } else {
                            setState(() => _acceptedTerms = false);
                          }
                        },
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: GestureDetector(
                            onTap: _showTermsDialog,
                            child: RichText(
                              text: TextSpan(
                                text: 'Aceito os ',
                                style: Theme.of(context).textTheme.bodySmall,
                                children: [
                                  TextSpan(
                                    text: 'Termos de Serviço',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                          decoration: TextDecoration.underline,
                                        ),
                                  ),
                                  TextSpan(
                                    text: ' e ',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  TextSpan(
                                    text: 'Política de Privacidade',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                          decoration: TextDecoration.underline,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Signup Button
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      final isLoading = state is AuthLoadingState;
                      final isEnabled = _emailVerified && _acceptedTerms && !isLoading;
                      
                      return ElevatedButton(
                        onPressed: isEnabled ? _handleSignup : null,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.white,
                                  ),
                                ),
                              )
                            : const Text('Criar Conta'),
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Google Sign In (apenas para mobile)
                  if (_isMobileApp()) ...[
                    Row(
                      children: [
                        Expanded(child: Divider(color: AppColors.grey300)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Ou cadastre-se com',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.grey500,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: AppColors.grey300)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    GoogleSignInButton(
                      customLabel: 'Cadastrar com Google',
                      onSuccess: () {
                        // Navega automaticamente para home após signup bem-sucedido
                        // ignore: use_build_context_synchronously
                        Navigator.of(context).pushReplacementNamed('/home');
                      },
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Login Link
                  Center(
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: RichText(
                        text: TextSpan(
                          text: 'Já tem uma conta? ',
                          style: Theme.of(context).textTheme.bodySmall,
                          children: [
                            TextSpan(
                              text: 'Faça login',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
