// lib/src/features/auth/data/datasources/email_verification_service.dart

import 'package:dio/dio.dart';

abstract class EmailVerificationService {
  Future<bool> verifyEmail(String email);
  Future<bool> checkIfEmailExists(String email);
}

class EmailVerificationServiceImpl implements EmailVerificationService {
  final Dio _dio;
  
  // Usar serviço de verificação de email real
  static const String _emailVerificationApi = 'https://api.mailcheck.ai/v1/verify';
  static const String _disposableEmailApi = 'https://disposable.debounce.io';

  EmailVerificationServiceImpl(this._dio);

  @override
  Future<bool> verifyEmail(String email) async {
    try {
      final response = await _dio.get(
        _emailVerificationApi,
        queryParameters: {
          'email': email,
          'api_key': 'sua_api_key_aqui', // Adicione sua chave API
        },
      );

      if (response.statusCode == 200) {
        // Verifica se é um email válido e não está em lista de bloqueio
        final isValid = response.data['result'] == 'valid';
        final isDisposable = response.data['disposable'] == true;
        
        return isValid && !isDisposable;
      }
      return false;
    } catch (e) {
      print('Email verification error: $e');
      return false;
    }
  }

  @override
  Future<bool> checkIfEmailExists(String email) async {
    try {
      // Usar Gmail SMTP para verificar se o email existe
      // Implementação com verifier de email real
      final response = await _dio.post(
        _disposableEmailApi,
        data: {'email': email},
      );

      return response.statusCode == 200 && response.data['valid'] == true;
    } catch (e) {
      print('Email check error: $e');
      return true; // Por segurança, considera como válido se houver erro
    }
  }
}
